#!/bin/bash
# Continuous capture that survives reboots and USB drops. Usage: kayit.sh <dir> <minutes>
D=$1; mkdir -p "$D"; A="adb"; end=$(( $(date +%s) + $2*60 ))
( while [ $(date +%s) -lt $end ]; do
    # Resume from the last saved line, so a USB drop leaves no gap (a few lines may repeat).
    last=$(tail -c 20000 "$D/logcat.log" 2>/dev/null | grep -aoE '^[0-9]{2}-[0-9]{2} [0-9:]{8}\.[0-9]{3}' | tail -1)
    $A logcat -b all -v threadtime -T "${last:-1}" >> "$D/logcat.log" 2>/dev/null
    echo "=== logcat dropped $(date '+%F %T') ===" >> "$D/logcat.log"; sleep 1
  done ) & L=$!
trap 'kill $L 2>/dev/null; pkill -P $L 2>/dev/null' EXIT
while [ $(date +%s) -lt $end ]; do
  { echo "##### $(date '+%F %T')"
    $A shell 'uptime; echo "pids sf=$(pidof surfaceflinger) ss=$(pidof system_server) hwc=$(pidof android.hardware.graphics.composer@2.1-service) bt=$(pidof com.android.bluetooth)"; echo "freq $(cat /sys/devices/system/cpu/cpu*/cpufreq/scaling_cur_freq | tr "\n" " ") temp $(cat /sys/class/power_supply/*/temp | tr "\n" " ")"; free -m | sed -n 2,4p; top -b -q -n1 -m 6 -o PID,%CPU,RES,ARGS; dumpsys power | grep mWakefulness=; dumpsys window | grep mCurrentFocus' 2>&1 || echo "tablet unreachable"
  } >> "$D/durum.log"
  sleep 10
done
