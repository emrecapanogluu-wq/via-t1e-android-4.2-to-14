#!/bin/bash
set -eu
cd "$(dirname "$0")"
dir="$(date +%H%M%S)-art"
mkdir "$dir"
a=(adb)
test "$("${a[@]}" get-state)" = device
"${a[@]}" shell 'uname -a; sha256sum /system/apex/com.android.art.apex; getprop dalvik.vm.extra-opts; getprop dalvik.vm.usejit' > "$dir/runtime.txt"
"${a[@]}" logcat -b all -v threadtime > "$dir/all.log" &
logger=$!
trap 'kill "$logger" 2>/dev/null || true' EXIT
"${a[@]}" shell '
logcat -b events -v brief | while IFS= read -r event; do
    case "$event" in
        *boot_progress*|*wm_activity_launch_time*|*am_crash*|*am_anr*|*sf_stop_bootanim*)
            echo "$event"
            if [ "$(getprop sys.boot_completed)" = 1 ]; then
                echo sys.boot_completed=1
                pidof system_server
                dumpsys window windows | grep -E "mCurrentFocus|mFocusedApp"
                break
            fi ;;
    esac
done' | tee "$dir/events.log"
