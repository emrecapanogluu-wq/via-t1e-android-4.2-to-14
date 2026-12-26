#!/bin/bash
# Install image N from running Android, boot it, wait for boot_completed. Usage: kur.sh <N> <bzImage>
cd .; A="adb"
$A reboot; sleep 15; for i in $(seq 60); do [ "$(adb devices | awk '$1=="<DEVICE_SERIAL>"{print $2}')" = recovery ] && $A shell 'pidof recovery' >/dev/null 2>&1 && break; sleep 1; done; sleep 5
nohup bash trial.sh - $2 normal$1-k13.log > trial$1-k13.out 2>&1 &
for i in $(seq 200); do sleep 3; [ "$($A shell 'getprop ro.t1e.image; getprop sys.boot_completed' 2>/dev/null | tr -d '\r\n')" = ${1}1 ] && break; done
$A shell 'echo image=$(getprop ro.t1e.image) boot=$(getprop sys.boot_completed); uptime'
