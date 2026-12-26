#!/bin/bash
set -eu
cd "$(dirname "$0")"
dir=$(date +%H%M%S)-android
mkdir "$dir"
cd "$dir"
a=(adb)
test "$("${a[@]}" get-state)" = device
"${a[@]}" shell '
uname -a
for p in ro.build.version.release ro.lineage.version sys.boot_completed init.svc.bootanim init.svc.netd init.svc.surfaceflinger; do echo "$p=$(getprop "$p")"; done
cat /proc/uptime
cat /proc/modules
cat /sys/class/power_supply/*/temp
for s in netd connectivity wifi bluetooth_manager audio media.camera sensorservice input window; do service check "$s"; done
ps -A | grep -E "system_server|systemui|launcher3|bootanimation|setupwizard"
' | tee state.txt
"${a[@]}" logcat -b crash -d > crash.log
"${a[@]}" logcat -b events -d > events.log
grep -E 'boot_progress|am_crash|am_anr|watchdog:|wm_activity_launch_time' events.log | tail -12
grep -E 'FATAL EXCEPTION|Abort message:|Caused by:|Process: ' crash.log | tail -12
grep -q '^sys.boot_completed=1' state.txt || exit 2
for s in window input sensorservice display audio media.camera bluetooth_manager battery SurfaceFlinger; do
    "${a[@]}" shell "dumpsys -t 6 $s" > "$s.txt" || echo "$s dump failed"
done
grep -E 'mCurrentFocus|mFocusedApp' window.txt | head -3
grep -E 'ft5x|SurfaceOrientation|SurfaceWidth|SurfaceHeight' input.txt | head -8
grep -iE 'number of camera|camera devices' media.camera.txt | head -4
grep -i 'accelerometer' sensorservice.txt | head -4
"${a[@]}" shell 'cmd wifi status | head -2; wm size; wm density; cat /proc/asound/cards; cat /proc/meminfo | head -5'
