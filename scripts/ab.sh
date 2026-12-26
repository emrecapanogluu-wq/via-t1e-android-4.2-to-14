#!/bin/bash
cd .; a() { adb shell "$@"; }
m() { echo "### $1"; bash hiz.sh 2>/dev/null | grep -E "frames median|Total frames" | sed -E 's/(95th : [0-9]+ms).*/\1/'; }
rs() { a 'am force-stop com.android.launcher3; am crash com.android.systemui >/dev/null 2>&1; sleep 9; pidof com.android.systemui'; }
set3() { a "setprop debug.hwui.use_buffer_age $1; setprop debug.hwui.use_partial_updates $1; setprop debug.hwui.render_dirty_regions $1; getprop debug.hwui.use_buffer_age"; }
set3 false; rs; m base-1
set3 true; rs; m partial-1; m partial-2; adb exec-out screencap -p > partial.png
set3 false; rs; m base-2
a 'service call SurfaceFlinger 1008 i32 1' ; m nooverlay-1; a 'service call SurfaceFlinger 1008 i32 0'
a 'cat /proc/gburst/* 2>/dev/null | grep -E "uptime|:  *[0-9]+\.[0-9]"; cat /sys/class/power_supply/*/temp; pidof surfaceflinger'
