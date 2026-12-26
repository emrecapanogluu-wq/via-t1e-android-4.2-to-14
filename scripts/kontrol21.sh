#!/bin/bash
A="adb"
$A root; sleep 3; $A wait-for-device
$A shell 'uname -v; for i in $(seq 10); do cmd wifi status | grep -q "is connected to" && break; sleep 3; done; cmd wifi status | grep connected | cut -c1-80; cmd wifi list-scan-results | cut -c1-80; dumpsys battery | grep -E "powered: true|status|level"; getprop init.svc.t1e_thermal; mount | grep -q debugfs || mount -t debugfs none /sys/kernel/debug; grep -iE "bt_|audience|reset" /sys/kernel/debug/gpio; grep -iE "jack|headset|hs" /proc/interrupts; dmesg > /data/local/tmp/dm.txt; grep -c write-back /data/local/tmp/dm.txt; grep -iE "bt_lpm|bcm_bt|a1026" /data/local/tmp/dm.txt | tail -8; cat /proc/sys/net/core/rmem_max
for n in 1 2 3; do cmd bluetooth_manager enable >/dev/null; sleep 6; echo "ac: $(dumpsys bluetooth_manager | grep -m1 state:)"; cmd bluetooth_manager disable >/dev/null; sleep 4; echo "kapa: $(dumpsys bluetooth_manager | grep -m1 state:)"; done; logcat -d -s t1e-thermal | tail -5'
