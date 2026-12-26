#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
device(){ adb "$@"; }
test "$(device get-state)" = recovery
device shell 'set -e; mkdir -p /tmp/os /tmp/check; mount -t ext4 -o nosuid,nodev /dev/block/mmcblk0p8 /tmp/os; cd /tmp/os/a14; sha256sum ramdisk.img | grep ^834287f3c2a7e33cb6f81583bd72465abe18ccc8cee90999b6f7ffa19502ea25; cat /sys/class/power_supply/*/temp'
device push -Z build/normal4gz.sqfs /tmp/os/a14/system.sqfs
device shell 'set -e; cd /tmp/os/a14; chmod 644 system.sqfs; sync; sha256sum system.sqfs | grep ^d350cb415e65c927f73293e649a5cba9cabee125dd97097cd0d04da7301294e0; losetup -r /dev/block/loop0 /tmp/os/a14/system.sqfs; echo attached; mount -t squashfs -o ro /dev/block/loop0 /tmp/check; echo mounted; grep pvr_sync /tmp/check/system/vendor/etc/ueventd.rc; grep -E "^ro.hardware.egl|^dalvik.vm.image-dex2oat-filter" /tmp/check/system/build.prop; if grep ^libfmjni /tmp/check/system/etc/public.libraries.txt; then exit 3; fi; umount /tmp/check; losetup -d /dev/block/loop0; cat /sys/class/power_supply/*/temp'
