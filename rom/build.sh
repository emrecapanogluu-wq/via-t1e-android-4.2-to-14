#!/usr/bin/env bash
# Build Android 14 (LineageOS 21) for the VIA T1E / Ramos i9 from public sources.
#
#   rom/build.sh prepare   download the sources (about 100 GB) and apply every patch
#   rom/build.sh build     compile the ROM zip
#
# Needs Ubuntu 22.04 (x86_64), 300 GB of free disk and 32 GB of RAM or swap.
# BUILD_ROOT  source folder, default /opt/los21 (must be empty or created by this script)
# JOBS        parallel jobs, default: all cores
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ROOT="${BUILD_ROOT:-/opt/los21}"
BASE_URL=https://github.com/furkngld/lineage-21.0-asus-T00F.git
BASE_REV=dd98d20573003b311eb9ac5cc777914c5c333d1e
BASE="$ROOT/.repo/t1e-base"   # inside .repo, which the Android build does not scan
export GIT_CEILING_DIRECTORIES="$(dirname "$ROOT")"   # git apply must not find an outer repository
STAMP="$ROOT/.t1e-prepared"

need() { for c in "$@"; do command -v "$c" >/dev/null || { echo "missing tool: $c" >&2; exit 1; }; done; }

prepare() {
  need git git-lfs repo rsync patch python3 zcat
  if [ -e "$STAMP" ]; then echo "already prepared: $ROOT"; return; fi
  if [ -e "$ROOT/.t1e-patching" ]; then
    echo "an earlier run stopped while patching; start again with an empty $ROOT" >&2; exit 1
  fi
  mkdir -p "$ROOT"; cd "$ROOT"

  # 1. Android itself, every project pinned to the revision we built.
  local groups=default,-mips,-darwin,-notdefault,-qcom
  repo init -u https://github.com/LineageOS-UL/android.git -b lineage-21.0 --depth=1 -g "$groups"
  cp "$HERE/rom/manifest-pinned.xml" .repo/manifests/t1e.xml
  repo init -m t1e.xml --depth=1 -g "$groups"
  repo sync -c --no-clone-bundle --no-tags --force-sync -j"${SYNC_JOBS:-8}"
  if [ -d external/chromium-webview/prebuilt/x86 ]; then
    git -C external/chromium-webview/prebuilt/x86 lfs pull
  fi

  # 2. The base project for this chip, at the revision this port was written for.
  [ -d "$BASE/.git" ] || git clone "$BASE_URL" "$BASE"
  git -C "$BASE" checkout -q "$BASE_REV"

  # 3. Base project trees and patches, then ours on top.
  touch .t1e-patching
  mkdir -p device/asus kernel/asus vendor/asus vendor/intel
  for d in device/asus/T00F kernel/asus/T00F vendor/asus/T00F vendor/intel/houdini; do
    rsync -a --delete "$BASE/$d/" "$d/"
  done
  bash "$BASE/scripts/apply-patches.sh" "$ROOT"
  zcat "$HERE/kernel/patches/t1e-kernel-all.patch.gz" | patch -p1 -s
  patch -p1 -s < "$HERE/kernel/patches/t1e-kernel-final.patch"
  patch -d kernel/asus/T00F -p1 -s < "$HERE/kernel/patches/t1e-kernel-late.patch"
  cp "$HERE/kernel/config/config-24" kernel/asus/T00F/arch/x86/configs/t1e_defconfig
  zcat "$HERE/device/patches/t1e-device-all.patch.gz" | git apply --whitespace=nowarn
  patch -d device/asus/T00F -p1 -s < "$HERE/device/patches/t1e-device-late.patch"
  while read -r dir file; do
    echo "PATCH $dir"
    patch -d "$dir" -p1 -s < "$HERE/platform/patches/$file"
  done < "$HERE/platform/patches/series"
  mv .t1e-patching "$STAMP"
  echo "ready: $ROOT"
}

build() {
  need ccache python3
  [ -e "$STAMP" ] || { echo "run '$0 prepare' first" >&2; exit 1; }
  cd "$ROOT"
  export BUILD_USERNAME=builder BUILD_HOSTNAME=build-host
  export KBUILD_BUILD_USER=builder KBUILD_BUILD_HOST=build-host
  export USE_CCACHE=1 CCACHE_EXEC="$(command -v ccache)" CCACHE_DIR="${CCACHE_DIR:-$HOME/.ccache}"
  export WITH_DEXPREOPT=false LANG=C
  set +eu
  source build/envsetup.sh
  source vendor/lineage/vars/aosp_target_release
  lunch "lineage_T00F-${aosp_target_release}-userdebug" || exit 1
  build/soong/soong_ui.bash --make-mode -j"${JOBS:-$(nproc)}" bacon || exit 1
  ls -lh "$ROOT"/out/target/product/T00F/lineage-*.zip
}

case "${1:-}" in
  prepare) prepare ;;
  build) build ;;
  *) sed -n '2,11p' "$0"; exit 1 ;;
esac
