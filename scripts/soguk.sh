#!/bin/bash
# Cold start time, major faults and disk reads. Usage: soguk.sh <label> <rounds> ; appends to soguk.tsv
cd .
adb shell "input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard; R=$2; "'
v() { awk "/^pgmajfault/{print \$2}" /proc/vmstat; }; rd() { awk "\$3==\"mmcblk0\"{print int(\$6/2048)}" /proc/diskstats; }
for i in $(seq $R); do for c in com.opera.browser com.google.android.youtube; do
 a=$(cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.LAUNCHER $c | tail -1)
 input keyevent KEYCODE_HOME; am force-stop $c; sleep 3; f=$(v); d=$(rd); p=$(awk "/^cpu /{print \$2+\$3+\$4}" /proc/stat)
 t=$(am start -W -n $a | sed -n "s/TotalTime: //p"); sleep 6
 q=$(awk "/^cpu /{print \$2+\$3+\$4}" /proc/stat)
 echo "$c ilk_ekran=${t}ms fault=$(( $(v)-f )) okuma=$(( $(rd)-d ))MB cpu=$(( (q-p)*10 ))ms load=$(cut -d" " -f1 /proc/loadavg)"; am force-stop $c
done; done; input keyevent KEYCODE_HOME' | tr -d '\r' | sed "s/^/$(date +%T)	$1	/" | tee -a soguk.tsv
