#!/bin/bash
# UI workload for the profile-collecting libhwui; ends by writing the counters. Usage: egit.sh
adb shell 'input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard; input keyevent KEYCODE_HOME; sleep 1
for i in 1 2 3; do cmd statusbar expand-notifications; sleep 1; cmd statusbar expand-settings; sleep 1; cmd statusbar collapse; sleep 1; input swipe 960 1000 960 250 250; sleep 1; input swipe 960 900 960 300 250; sleep 1; input keyevent KEYCODE_HOME; sleep 1; done
am start -a android.settings.SETTINGS >/dev/null; sleep 3; for i in 1 2 3; do input swipe 960 1000 960 250 200; sleep 1; input swipe 960 250 960 1000 200; sleep 1; done
input keyevent KEYCODE_APP_SWITCH; sleep 2; input keyevent KEYCODE_HOME; sleep 1
for p in com.android.systemui com.android.launcher3 com.android.settings; do dumpsys gfxinfo $p >/dev/null; done; ls -la /data/misc/trace/hwui'
