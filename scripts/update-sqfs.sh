#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
file="$1"
device() { adb "$@"; }
test "$(device get-state)" = recovery
device shell 'set -e; grep "^/dev/block/mmcblk0p8 /tmp/os " /proc/mounts; cd /tmp/os/a14; sha256sum ramdisk.img | grep ^834287f3c2a7e33cb6f81583bd72465abe18ccc8cee90999b6f7ffa19502ea25'
h=$(shasum -a 256 "$file" | awk '{print $1}')
device push -Z "$file" /tmp/t1e-sys.sqfs
device shell "set -e; sha256sum /tmp/t1e-sys.sqfs | grep ^$h; mkdir -p /tmp/check; mount -t squashfs -o loop,ro /tmp/t1e-sys.sqfs /tmp/check; grep pvr_sync /tmp/check/system/vendor/etc/ueventd.rc; grep ^ro.adb.secure=1 /tmp/check/system/build.prop; grep zygote-start /tmp/check/system/etc/init/t1e_diag.rc; grep ^ro.hardware.egl=POWERVR /tmp/check/system/build.prop; if grep ^libfmjni /tmp/check/system/etc/public.libraries.txt; then exit 3; fi; umount /tmp/check; cd /tmp/os/a14; cp /tmp/t1e-sys.sqfs system.sqfs; chmod 644 system.sqfs; sync; sha256sum system.sqfs | grep ^$h; rm /tmp/t1e-sys.sqfs"
