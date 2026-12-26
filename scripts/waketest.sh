#!/bin/bash
# Screen off/on cycles: this is what crashed surfaceflinger in image 11. Usage: waketest.sh <cycles>
adb shell "s=\$(pidof surfaceflinger); ok=0
for r in \$(seq $1); do
 input keyevent KEYCODE_SLEEP; sleep 2; dumpsys power | grep -q mWakefulness=Asleep || echo \"round \$r: did not sleep\"
 input keyevent KEYCODE_WAKEUP; sleep 2; dumpsys power | grep -q mWakefulness=Awake && ok=\$((ok+1))
 wm dismiss-keyguard; sleep 1
 n=\$(pidof surfaceflinger); [ \"\$n\" = \"\$s\" ] || { echo CRASH round=\$r sf=\$s-\$n; exit; }
done; echo DONE cycles=$1 awake=\$ok sf=\$s"
