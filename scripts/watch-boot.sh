#!/bin/bash
cd "$(dirname "$0")"
d=$(date +%H%M%S)-boot
mkdir "$d"
a=(adb)
"${a[@]}" wait-for-device
"${a[@]}" shell 'logcat -b crash -b main -b system -v threadtime -s libc:F DEBUG:F libEGL:V SurfaceFlinger:V OpenGLRenderer:V AndroidRuntime:E IMGSRV:E BootAnimation:V ActivityManager:I' > "$d/render.log" &
l=$!
trap 'kill "$l" 2>/dev/null' EXIT
"${a[@]}" shell 'for n in $(seq 1 55); do echo "uptime=$(cat /proc/uptime) temp=$(cat /sys/class/power_supply/*/temp) boot=$(getprop sys.boot_completed) sf=$(pidof surfaceflinger) anim=$(getprop init.svc.bootanim) system=$(pidof system_server) egl=$(getprop persist.graphics.egl)"; sleep 6; done' | tee "$d/live.log"
