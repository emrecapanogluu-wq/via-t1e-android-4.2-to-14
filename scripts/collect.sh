#!/bin/bash
set -eu
cd "$(dirname "$0")"
device() { adb "$@"; }
test "$(device get-state)" = recovery
d="$(date +%H%M%S)-recovery"
mkdir "$d"
device shell 'cat /proc/uptime; cat /sys/class/power_supply/*/uevent | grep -E "STATUS=|CAPACITY=|TEMP="; grep ERROR /tmp/recovery.log; cat /proc/mounts | grep mmc || true'
device pull /tmp/recovery.log "$d/"
device pull /sys/fs/pstore "$d/pstore" || true
device shell dmesg > "$d/dmesg.txt"
device shell 'set -e; mkdir -p /tmp/os /tmp/ic /tmp/idata; mount -t ext4 -o ro,noload /dev/block/mmcblk0p8 /tmp/os; mount -t ext4 -o ro,noload /dev/block/mmcblk0p6 /tmp/ic; mount -t ext4 -o ro,noload /dev/block/mmcblk0p9 /tmp/idata; ls -l /tmp/os/a14 /tmp/ic; ls -ld /tmp/idata/{system,dalvik-cache,app,misc,tombstones,anr,property,local} || true; ls -lt /tmp/idata/tombstones | head'
for path in /tmp/os/a14/first-stage.log /tmp/ic/t1e-kernel.log /tmp/ic/t1e-android.log /tmp/ic/t1e-state.log; do device pull "$path" "$d/" || true; done
device shell 'umount /tmp/ic; umount /tmp/idata; umount /tmp/os'
