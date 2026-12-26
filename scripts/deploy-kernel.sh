#!/bin/bash
# deploy-kernel.sh <bzImage>: from recovery, install the kernel and arm a one-shot Android boot.
set -euo pipefail
cd "$(dirname "$0")"
d() { adb "$@"; }
test "$(d get-state)" = recovery
sha() { shasum -a 256 "$1" | cut -c1-64; }
d push "$1" /tmp/os/a14/bzImage.new >/dev/null
d push build/boot-test.img /tmp/os/a14/trial.img >/dev/null
d push build/recovery-t1e2.img /tmp/os/a14/next-recovery.img >/dev/null
d shell "set -e; cd /tmp/os/a14
sha256sum bzImage.new | grep ^$(sha "$1"); sha256sum trial.img | grep ^$(sha build/boot-test.img); sha256sum next-recovery.img | grep ^$(sha build/recovery-t1e2.img)
test -e bzImage.k8 || cp bzImage bzImage.k8
chmod 644 bzImage.new trial.img next-recovery.img; mv bzImage.new bzImage; mv trial.img ramdisk.img; sync; ls -l; cd /; umount /tmp/os; e2fsck -fn /dev/block/mmcblk0p8 | tail -2; sync"
d reboot
