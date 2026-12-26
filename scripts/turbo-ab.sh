#!/bin/bash
# Interleaved A/B of the GPU turbo thresholds, starting only when the tablet is idle.
A="adb shell"
idle() { for i in $(seq 40); do l=$($A 'cut -d" " -f1 /proc/loadavg' | tr -d '\r'); awk "BEGIN{exit !($l<4.5)}" && return; sleep 5; done; echo "not idle: $l"; }
n=0
for t in "60 80" "10 20" "60 80" "10 20"; do
  n=$((n+1)); set -- $t; idle
  $A "echo $1 > /proc/gburst/threshold_low; echo $2 > /proc/gburst/threshold_high; for c in 0 1 2 3; do echo 2000000 > /sys/devices/system/cpu/cpu\$c/cpufreq/scaling_max_freq; done"
  bash olc.sh "pgo-turbo$2-$n"
done
