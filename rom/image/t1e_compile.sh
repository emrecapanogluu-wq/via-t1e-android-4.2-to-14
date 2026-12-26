#!/system/bin/sh
# Precompile the apps in use once per system image: without it they run interpreted.
# Google first: its processes time out at startup and restart in a loop until compiled.
m=/data/vendor/t1e/compiled
v=$(getprop ro.t1e.dexset)
[ "$(cat $m 2>/dev/null)" = "$v" ] && exit 0
sleep 20
ok=1
for x in "speed com.android.launcher3" "verify com.google.android.gsf" "speed-profile com.google.android.gms" "speed-profile com.android.vending" "speed com.android.systemui" "speed com.android.inputmethod.latin" "speed com.android.settings" "speed com.android.camera2" "speed-profile com.google.android.youtube" "speed-profile com.android.chrome" "speed-profile com.opera.browser"; do
  set -- $x
  pm path $2 >/dev/null 2>&1 || continue
  r=$(/system/bin/cmd package compile -m $1 -f $2 2>&1 | tail -1)
  echo "t1e_compile: $2 $1 $r" > /dev/kmsg
  [ "$r" = Success ] || ok=0
done
[ $ok = 1 ] && echo "$v" > $m
