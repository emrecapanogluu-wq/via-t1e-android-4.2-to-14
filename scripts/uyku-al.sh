#!/bin/bash
# Wait for unplug + replug, then pull the suspend test logs. Usage: uyku-al.sh <dir>
cd .; mkdir -p "$1"; d() { adb "$@"; }
st() { adb devices | awk '$1=="<DEVICE_SERIAL>"{print $2}'; }
n=0; for i in $(seq 1800); do [ -z "$(st)" ] && n=$((n+1)) || n=0; [ $n -ge 5 ] && break; sleep 1; done
[ $n -ge 5 ] || { echo "kablo cikmadi"; exit 1; }; date "+cikti %T"
for i in $(seq 2400); do [ "$(st)" = device ] && break; sleep 1; done; date "+geri geldi %T"
d root >/dev/null; sleep 4; d wait-for-device
for f in $(d shell 'ls /data/local/tmp/uyku*.txt /data/local/tmp/uyku.log' | tr -d '\r'); do d pull $f "$1"/ >/dev/null; done
d shell dmesg > "$1"/dmesg-son.txt
grep -vE "^pci|^TARGET|^COND" "$1"/uyku.log
d shell 'uname -v; uptime; pgrep -f uyku.sh; grep ft5x /proc/interrupts; grep -E "^(success|fail|failed_[a-z]*):" /d/suspend_stats | tr "\n" " "; sed -n 5,9p /d/mid_pmu_states'
grep -hE "returns -|suspend busy|ignore suspend|suspend error|not prepared|failed to|uyku.sh|WARNING:|BUG" "$1"/dmesg-son.txt | grep -v pktfilter | tail -40
