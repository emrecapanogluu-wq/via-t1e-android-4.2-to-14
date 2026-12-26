#!/bin/bash
# Sustained mixed load, run on the tablet so a USB drop cannot stop it. Usage: yuk.sh <minutes>
adb shell 'cat > /data/local/tmp/yuk-dev.sh' <<'D'
end=$(( $(cut -d. -f1 /proc/uptime) + $1*60 )); O=/data/local/tmp/yuk.log; : > $O; n=0
top() { cmd package resolve-activity --brief -c android.intent.category.LAUNCHER -a android.intent.action.MAIN $1 | tail -1; }
sf=$(pidof surfaceflinger); ss=$(pidof system_server)
L="com.google.android.youtube com.opera.browser com.android.settings org.lineageos.glimpse com.android.vending com.android.camera2 com.android.deskclock"
for p in $L; do eval "c_$(echo $p | tr . _)=\$(top $p)"; done
while [ $(cut -d. -f1 /proc/uptime) -lt $end ]; do
  n=$((n+1)); o=""
  for p in $L; do eval "c=\$c_$(echo $p | tr . _)"; t=$(am start -W -n $c -a android.intent.action.MAIN -c android.intent.category.LAUNCHER | grep TotalTime | tr -dc 0-9)
    o="$o ${p##*.}=$t"; sleep 2; for i in 1 2 3; do input swipe 320 600 320 200 250; done; sleep 1
    [ $p = com.google.android.youtube ] && sleep 6; done
  cmd statusbar expand-settings; sleep 1; cmd statusbar collapse; input keyevent KEYCODE_HOME
  [ $((n%${SLEEP_EVERY:-1})) = 0 ] && { input keyevent KEYCODE_SLEEP; sleep 2; input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard; }
  echo "$(date +%T) tur=$n$o isi=$(cat /sys/class/thermal/thermal_zone*/temp | tr '\n' '/') maxf=$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_max_freq) $(grep -E 'MemFree|SwapFree' /proc/meminfo | tr -s ' \n' ' ') vmalloc=$(grep VmallocUsed /proc/meminfo | tr -dc 0-9) sf=$([ "$(pidof surfaceflinger)" = "$sf" ] && echo ayni || echo DEGISTI) ss=$([ "$(pidof system_server)" = "$ss" ] && echo ayni || echo DEGISTI)" >> $O
done; input keyevent KEYCODE_HOME; echo BITTI >> $O
D
adb shell "nohup sh /data/local/tmp/yuk-dev.sh $1 >/dev/null 2>&1 &"
