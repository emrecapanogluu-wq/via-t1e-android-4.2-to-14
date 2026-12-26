#!/bin/bash
# CPU profile of SystemUI while the shade opens and closes; needs adb root. Usage: prof.sh
a() { adb shell "$@"; }
a 'input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard; input keyevent KEYCODE_HOME; cd /data/local/tmp; (for i in 1 2 3 4 5; do cmd statusbar expand-settings; sleep 1; cmd statusbar collapse; sleep 1; done) & ./simpleperf record -e cpu-cycles -f 2000 -g -a --duration 10 -o p.data 2>&1 | tail -3
echo "=== by process"; ./simpleperf report -i p.data --sort comm,pid -n 2>/dev/null | head -24
P=$(pidof com.android.systemui); echo "=== SystemUI threads"; ./simpleperf report -i p.data --pids $P --sort comm,tid 2>/dev/null | sed -n 5,16p
echo "=== RenderThread libs"; ./simpleperf report -i p.data --pids $P --comms RenderThread --sort dso 2>/dev/null | sed -n 5,18p
echo "=== RenderThread symbols"; ./simpleperf report -i p.data --pids $P --comms RenderThread --sort dso,symbol 2>/dev/null | sed -n 5,45p'
