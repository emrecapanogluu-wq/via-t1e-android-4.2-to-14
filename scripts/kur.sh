#!/bin/bash
# Install image N from running Android, boot it, wait for boot_completed. Usage: kur.sh <N> <bzImage>
cd .; A="adb"
st() { adb devices | awk '$1=="<DEVICE_SERIAL>"{print $2}'; }
# A USB drop can swallow the reboot command: repeat it until the tablet really goes away from Android.
[ "$(st)" = recovery ] || { for i in $(seq 20); do $A root >/dev/null; sleep 4; $A push build/new28/t1e_boot.sh /data/local/tmp/ >/dev/null; $A shell "sh /data/local/tmp/t1e_boot.sh recovery" && $A reboot && sleep 15 && [ "$(st)" != device ] && break; sleep 2; done; }
for i in $(seq 240); do [ "$(st)" = recovery ] && $A shell 'pidof recovery' >/dev/null 2>&1 && break; sleep 1; done
# Recovery drops USB once about 20 s after its kernel starts: need 8 good checks in a row.
ok=0; for i in $(seq 60); do if [ "$(st)" = recovery ]; then ok=$((ok+1)); else ok=0; fi; [ $ok -ge 8 ] && [ "$($A shell 'cut -d. -f1 /proc/uptime' 2>/dev/null | tr -d '\r')" -ge 40 ] 2>/dev/null && break; sleep 1; done
[ "$(st)" = recovery ] || { echo "tablet did not reach recovery; nothing written"; exit 1; }
nohup bash trial.sh build/normal$1.sqfs $2 normal$1.log > trial$1.out 2>&1 &
for i in $(seq 200); do sleep 3; kill -0 $! 2>/dev/null || { tail -5 trial$1.out; exit 1; }; [ "$($A shell 'getprop ro.t1e.image; getprop sys.boot_completed' 2>/dev/null | tr -d '\r\n')" = ${1}1 ] && break; done
$A shell 'echo image=$(getprop ro.t1e.image) boot=$(getprop sys.boot_completed); uptime'
