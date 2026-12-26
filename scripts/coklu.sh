#!/bin/bash
# Open several apps in turn, then switch between them. Reports launch times, survivors, memory.
adb shell 'input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard; input keyevent KEYCODE_HOME
o() { n=$1; shift; r=$(am start -W "$@" 2>&1 | grep -E "LaunchState|TotalTime" | tr "\n" " "); echo "$n $r"; sleep 3; }
for t in ilk donus; do echo "== $t"
o jelly -n org.lineageos.jelly/.MainActivity -a android.intent.action.VIEW -d https://tr.wikipedia.org/wiki/T%C3%BCrkiye
o opera -p com.opera.browser -a android.intent.action.VIEW -d https://www.wikipedia.org
o ayarlar -a android.settings.SETTINGS
o kamera -n com.android.camera2/com.android.camera.CameraActivity
o galeri -n org.lineageos.glimpse/.MainActivity
o playstore -a android.intent.action.MAIN -c android.intent.category.LAUNCHER -p com.android.vending
done
for p in org.lineageos.jelly com.opera.browser com.android.settings com.android.camera2 org.lineageos.glimpse com.android.vending; do echo "$p pid=$(pidof $p)"; done
grep -E "MemAvail|MemFree|SwapFree|VmallocUsed|VmallocChunk" /proc/meminfo; cat /sys/class/thermal/thermal_zone*/temp | tr "\n" " "; uptime; screencap -p /data/local/tmp/m1.png; dumpsys account | grep -c "Account {"'
