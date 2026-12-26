#!/bin/bash
# Repeats the drawer/shade/recents gestures and reports compositor restarts. Usage: uitest.sh <rounds>
A="adb shell"
$A "svc power stayon true; input keyevent KEYCODE_WAKEUP; sleep 2; wm dismiss-keyguard; sleep 2; dumpsys power | grep -q mWakefulness=Awake || { echo INVALID asleep; exit; }; dumpsys window | grep -q isKeyguardShowing=false || { echo INVALID locked; exit; }; s=\$(pidof surfaceflinger); echo start sf=\$s
for r in \$(seq $1); do
 input keyevent KEYCODE_HOME; sleep 0.6
 input swipe 960 1000 960 250 250; sleep 1
 input swipe 960 900 960 400 200; sleep 0.6
 input keyevent KEYCODE_HOME; sleep 0.5
 cmd statusbar expand-settings; sleep 0.8; cmd statusbar collapse; sleep 0.4
 am start -a android.settings.SETTINGS >/dev/null 2>&1; sleep 1.2
 input keyevent KEYCODE_APP_SWITCH; sleep 0.8
 n=\$(pidof surfaceflinger); [ \"\$n\" = \"\$s\" ] || { echo CRASH round=\$r sf=\$s-\$n; exit; }
done; dumpsys power | grep -q mWakefulness=Awake || { echo INVALID slept; exit; }; echo OK rounds=$1 sf=\$s"
