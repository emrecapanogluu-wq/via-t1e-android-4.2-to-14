#!/bin/bash
# One labelled speed run with GPU residency and temperatures. Usage: olc.sh <label>
A="adb shell"
b=$($A 'cat /proc/gburst/state_times' | tr -d '\r'); l=$($A 'cut -d" " -f1 /proc/loadavg' | tr -d '\r')
bash hiz.sh > "olcum-$1.txt"
a=$($A 'cat /proc/gburst/state_times' | tr -d '\r')
echo "== $1 (load before $l)"
grep -oE "^(launcher3|systemui) Total frames rendered: [0-9]+ Janky frames: [0-9]+ \([0-9.]+%\) 50th : [0-9]+ms 90th : [0-9]+ms|frames median.*" "olcum-$1.txt"
echo "gburst state_times before: $b"; echo "gburst state_times after:  $a"
echo "temps: $($A 'cat /sys/class/thermal/thermal_zone*/temp' | tr '\r\n' '  ')"
