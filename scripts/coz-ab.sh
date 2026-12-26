#!/bin/bash
# Interleaved comparison of render resolutions, each started on an idle tablet.
A="adb shell"
idle() { sleep 8; for i in $(seq 40); do l=$($A 'cut -d" " -f1 /proc/loadavg' | tr -d '\r'); awk "BEGIN{exit !($l<4.5)}" && return; sleep 5; done; echo "not idle: $l"; }
n=0
for t in "1920x1200 240" "1600x1000 200" "1280x800 160" "1920x1200 240" "1600x1000 200" "1280x800 160"; do
  n=$((n+1)); set -- $t; $A "wm size $1; wm density $2"; idle
  $A "for c in 0 1 2 3; do echo 2000000 > /sys/devices/system/cpu/cpu\$c/cpufreq/scaling_max_freq; done"
  bash olc.sh "coz-$1-$n"; grep ^size "olcum-coz-$1-$n.txt"
  [ $n = 2 ] && adb exec-out screencap -p > ekran-1600.png
done
$A 'wm size reset; wm density reset'
