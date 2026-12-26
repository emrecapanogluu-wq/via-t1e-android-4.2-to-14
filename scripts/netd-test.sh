#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
dir="$(date +%H%M%S)-netd"
mkdir "$dir"
a=(adb)
test "$("${a[@]}" get-state)" = device
"${a[@]}" shell 'getprop ro.build.version.release; getprop ro.kernel.ebpf.supported; sha256sum /system/apex/com.android.tethering.apex; service check netd; cat /sys/class/power_supply/*/temp' | tee "$dir/check"
grep -q '^5b2b9ebe0c783e40c81868ad69bc1e2c1157582d4ec3a42e8396c2aa3a24be5a ' "$dir/check"
"${a[@]}" shell 'timeout 260 logcat -b all -v threadtime -s netd:I BpfHandler:W AndroidRuntime:E Watchdog:W DEBUG:F SystemServer:I ActivityManager:I SystemServiceManager:I boot_progress_enable_screen:I boot_progress_ams_ready:I boot_progress_system_run:I am_crash:I am_anr:I' | awk '
{print; fflush()}
/FATAL EXCEPTION|Abort message:|WATCHDOG KILLING SYSTEM PROCESS|boot_progress_enable_screen|Failed to boot system server/ {exit}
' | tee "$dir/boot.log"
