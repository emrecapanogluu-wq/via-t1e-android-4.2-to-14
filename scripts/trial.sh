#!/bin/bash
# trial.sh <sqfs|-> <bzImage> <log>: install, boot once, then stream logs until boot completes or dies.
cd "$(dirname "$0")"
d() { adb "$@"; }
st() { adb devices | awk '$1=="<DEVICE_SERIAL>"{print $2}'; }
d shell 'umount /tmp/ic 2>/dev/null; umount /tmp/os 2>/dev/null; mkdir -p /tmp/os; mount -t ext4 /dev/block/mmcblk0p8 /tmp/os' || exit 1
[ "$1" = - ] || bash update-sqfs2.sh "$1" || exit 1
bash deploy-kernel.sh "$2" || exit 1
sleep 12; for i in $(seq 200); do s=$(st); [ -n "$s" ] && [ "$s" != offline ] && [ "$s" != authorizing ] && break; sleep 1; done
echo "adb after $((i+12))s: $s"; [ "$s" = device ] || exit 2
d logcat -b all -v threadtime > "$3" 2>&1 &
L=$!
for i in $(seq 300); do sleep 2; [ "$(st)" = device ] || { echo "adb lost"; break; }
 [ "$(d shell getprop sys.boot_completed | tr -d '\r')" = 1 ] && { echo "BOOT COMPLETED"; break; }
 grep -aqE "FATAL EXCEPTION IN SYSTEM|WATCHDOG KILLING" "$3" && { echo "system_server crash"; break; }; done
date +%T; d shell 'uptime; cat /sys/class/power_supply/*/temp'
grep -aE "boot_progress|FATAL EXC|am_crash|am_anr|Fatal signal|WATCHDOG" "$3" | cut -c1-220 | tail -40
wait $L
