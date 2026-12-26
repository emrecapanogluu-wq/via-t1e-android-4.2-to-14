#!/bin/bash
# Fixed benchmark set; same scenarios for every image. Usage: kiyas.sh <label> [part: akis|liste|acilis|sistem]
# One line per scenario is appended to kiyas.tsv: time label scenario values
A="adb shell"; L=$1
kay() { while read -r l; do printf '%s\t%s\t%s\n' "$(date +%T)" "$L" "$l" | tee -a kiyas.tsv; done; }
$A 'cat > /data/local/tmp/k.sh' <<'S'
sf() { q=$(pidof surfaceflinger); set -- $(cut -d")" -f2 /proc/$q/task/$q/stat); echo $(( (${12}+${13})*10 )); }
ms() { cut -d' ' -f1 /proc/uptime | awk '{printf "%d",$1*1000}'; }
fr() { dumpsys gfxinfo $1 > /data/local/tmp/gi.txt; echo "$1 $(grep -E "Total frames|Janky frames:|^(50|90|95)th percentile" /data/local/tmp/gi.txt | sed "s/percentile//" | tr -s "\n " " ")"; }
durum() { echo "durum maxfreq=$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_max_freq) load=$(cut -d" " -f1 /proc/loadavg) dex2oat=$(pgrep dex2oat | wc -l) isi=$(cat /sys/class/thermal/thermal_zone*/temp | tr "\n" "/")"; }
z=$(wm size | tail -1); z=${z##* }; W=${z%x*}; H=${z#*x}; r=$(dumpsys input 2>/dev/null | grep -m1 -oE "orientation=(Rotation)?[0-9]+" | tr -dc 0-9)
case "$r" in 1|3|90|270) t=$W; W=$H; H=$t;; esac
up="input swipe $((W/2)) $((H*5/6)) $((W/2)) $((H/5)) 250"; dn="input swipe $((W/2)) $((H/4)) $((W/2)) $((H*5/6)) 250"
input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard; input keyevent KEYCODE_HOME; sleep 1; durum
case $1 in
akis) $up; sleep 1; input keyevent KEYCODE_HOME; cmd statusbar expand-settings; sleep 1; cmd statusbar collapse; sleep 1
 for p in com.android.launcher3 com.android.systemui; do dumpsys gfxinfo $p reset >/dev/null; done; a=$(sf); t0=$(ms)
 for i in 1 2 3 4; do $up; sleep 1; input keyevent KEYCODE_HOME; sleep 1; cmd statusbar expand-settings; sleep 1; cmd statusbar collapse; sleep 1; done
 b=$(sf); t1=$(ms); echo "sf_cpu_yuzde $(( (b-a)/((t1-t0)/100) ))"; fr com.android.launcher3; fr com.android.systemui;;
liste) am start -W -n com.android.settings/.Settings >/dev/null; sleep 2; dumpsys gfxinfo com.android.settings reset >/dev/null; a=$(sf); t0=$(ms)
 x=$((W/4)); for i in 1 2 3 4 5; do input swipe $x $((H*5/6)) $x $((H/4)) 250; sleep 1; input swipe $x $((H/3)) $x $((H*5/6)) 250; sleep 1; done; b=$(sf); t1=$(ms); echo "sf_cpu_yuzde $(( (b-a)/((t1-t0)/100) ))"; fr com.android.settings; input keyevent KEYCODE_HOME;;
acilis) for c in com.android.settings/.Settings com.android.camera2/com.android.camera.CameraActivity org.lineageos.glimpse/.MainActivity com.android.deskclock/.DeskClock; do p=${c%%/*}; t=""
 for i in 1 2 3; do am force-stop $p; input keyevent KEYCODE_HOME; sleep 1; t="$t $(am start -W -n $c | grep TotalTime | tr -dc 0-9)"; sleep 1; done
 echo "$p $(echo $t | tr " " "\n" | sort -n | sed -n 2p) ms ($t )"; am force-stop $p; done;;
coklu) L="com.opera.browser com.android.vending com.android.settings com.android.camera2 org.lineageos.glimpse com.google.android.youtube"
 for p in $L; do am force-stop $p; done; for p in $L; do cc=$(cmd package resolve-activity --brief -c android.intent.category.LAUNCHER -a android.intent.action.MAIN $p | tail -1); eval "c_$(echo $p | tr . _)=\$cc"; done
 for tur in ilk donus; do o=""; for p in $L; do eval "cc=\$c_$(echo $p | tr . _)"; o="$o $(echo $p | sed 's/.*\.//')=$(am start -W -n $cc -a android.intent.action.MAIN -c android.intent.category.LAUNCHER | grep TotalTime | tr -dc 0-9)"; sleep 2; done; echo "$tur$o"; done
 n=0; for p in $L; do [ -n "$(pidof $p)" ] && n=$((n+1)); done; echo "ayakta $n/6 $(grep -E 'MemFree|^Cached|SwapFree' /proc/meminfo | tr -s '\n ' ' ')";;
sistem) sync; echo 3 > /proc/sys/vm/drop_caches; dd if=/dev/block/mmcblk0p8 of=/dev/null bs=1048576 count=300 2>&1 | tail -1; dd if=/dev/zero of=/data/local/tmp/yaz bs=1048576 count=150 conv=fsync 2>&1 | tail -1; rm /data/local/tmp/yaz
 t0=$(ms); i=0; while [ $i -lt 200000 ]; do i=$((i+1)); done; echo "kabuk_dongu_ms $(( $(ms)-t0 ))"; free -m | sed -n 2,3p | tr -s "\n " " "; echo; uptime;;
esac; durum
S
for p in ${2:-akis liste acilis sistem}; do $A "sh /data/local/tmp/k.sh $p" | tr -d '\r' | sed "s/^/$p /" | kay; done
