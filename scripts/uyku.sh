#!/system/bin/sh
# Suspend test, runs on the tablet once the charger is unplugged. Log: /data/local/tmp/uyku.log
L=/data/local/tmp/uyku.log; : > $L
s() { echo "$(cut -d' ' -f1 /proc/uptime) $*" >> $L; echo "uyku.sh: $*" > /dev/kmsg; }
on() { cat /sys/class/power_supply/smb347-mains/online /sys/class/power_supply/smb347-usb/online 2>/dev/null | grep -q 1; }
n() { sed -n 's/^success: //p' /d/suspend_stats; }
i=0; while on; do sleep 1; i=$((i+1)); [ $i -gt 1800 ] && { s "kablo cikmadi"; exit 1; }; done
echo uyku_test > /sys/power/wake_lock     # keep Android's own suspend out of the way
s "kablo cikti"; sleep 4; input keyevent KEYCODE_SLEEP; sleep 4
ok=1; bt=1
for t in freezer devices devices platform processors core; do
  a=$(n); echo $t > /sys/power/pm_test; sync
  echo mem > /sys/power/state 2>/dev/null; r=$?
  s "asama $t rc=$r basari $a->$(n) son=$(sed -n '/last_failed_dev/,/last_failed_step/p' /d/suspend_stats | tr -s '\t\n ' ' ')"
  dmesg > /data/local/tmp/uyku-$t.txt; sync
  if [ $r != 0 ]; then
    [ $bt = 1 ] || { ok=0; break; }
    bt=0; s "Bluetooth kapatiliyor"; cmd bluetooth_manager disable >/dev/null; sleep 4
    a=$(n); echo mem > /sys/power/state 2>/dev/null; r=$?; s "asama $t (BT kapali) rc=$r basari $a->$(n)"
    dmesg > /data/local/tmp/uyku-$t-btkapali.txt; sync
    [ $r = 0 ] || { ok=0; break; }
  fi
  sleep 1
done
echo none > /sys/power/pm_test
if [ $ok = 1 ]; then for k in 1 2; do
  echo 0 > /sys/class/rtc/rtc0/wakealarm; echo +15 > /sys/class/rtc/rtc0/wakealarm; w=$?
  a=$(n); d=$(date +%s); u=$(cut -d. -f1 /proc/uptime); s "gercek uyku $k alarm_rc=$w"; sync
  echo mem > /sys/power/state 2>/dev/null; r=$?
  s "uyandi $k rc=$r basari $a->$(n) duvar=$(( $(date +%s)-d )) sn"; dmesg > /data/local/tmp/uyku-gercek$k.txt; sync; sleep 3
done; fi
cat /d/mid_pmu_states | sed -n 1,12p >> $L
echo uyku_test > /sys/power/wake_unlock
[ $bt = 1 ] || cmd bluetooth_manager enable >/dev/null
s "BITTI ok=$ok bt=$bt"; sync; input keyevent KEYCODE_WAKEUP
