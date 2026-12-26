#!/bin/bash
# Cold start times (ms), median of 3, page cache warm. Usage: acilis.sh <label>
A="adb shell"
$A 'input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard
for c in com.android.settings/.Settings com.android.camera2/com.android.camera.CameraActivity org.lineageos.glimpse/.MainActivity com.android.calculator2/.Calculator com.android.deskclock/.DeskClock; do
 p=${c%%/*}; t=""
 for i in 1 2 3; do am force-stop $p; input keyevent KEYCODE_HOME; sleep 1; t="$t $(am start -W -n $c | grep TotalTime | tr -dc 0-9)"; sleep 1; done
 echo "$p $(echo $t | tr " " "\n" | sort -n | sed -n 2p) ($t )"; am force-stop $p
done; input keyevent KEYCODE_HOME; echo "load $(cut -d" " -f1 /proc/loadavg) maxfreq $(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_max_freq) dex2oat $(pgrep dex2oat | wc -l)"' | tee "acilis-$1.txt"
