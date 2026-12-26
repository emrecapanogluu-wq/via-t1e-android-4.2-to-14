#!/system/bin/sh
# Passive log while unplugged: wall time, uptime, charge (uAh), suspend count, touch interrupts. No wake locks.
L=/data/local/tmp/pil.log; : > $L
on() { cat /sys/class/power_supply/smb347-mains/online /sys/class/power_supply/smb347-usb/online | grep -q 1; }
yaz() { echo "$(date +%T) $1 up=$(cut -d. -f1 /proc/uptime) q=$(cat /sys/class/power_supply/max17047_battery/charge_now) pct=$(cat /sys/class/power_supply/max17047_battery/capacity) uyku=$(sed -n 's/^success: //p' /d/suspend_stats) hata=$(sed -n 's/^fail: //p' /d/suspend_stats) dokunma=$(awk '/ft5x/{print $2+$3+$4+$5}' /proc/interrupts) s3=$(awk '$1=="s3"{print $2"/"$6"sn"}' /d/mid_pmu_states)" >> $L; }
yaz baslangic
while on; do sleep 2; done; yaz CIKTI
while ! on; do sleep 20; yaz .; done; yaz TAKILDI; sync
