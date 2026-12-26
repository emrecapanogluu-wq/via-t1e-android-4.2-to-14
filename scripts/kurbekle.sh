# Wait until the three store installs finish; print every change, give up after 15 min.
A="adb"; p=""
for i in $(seq 60); do
 c=$($A shell 'for x in com.google.android.youtube com.android.chrome com.kiloo.subwaysurf com.android.vending; do echo "$x $(dumpsys package $x 2>/dev/null | grep versionName | head -1 | sed "s/ *versionName=//")"; done' 2>/dev/null | tr -d '\r')
 [ "$c" != "$p" ] && { date +%T; echo "$c"; p=$c; }
 echo "$c" | grep -q "youtube 15.18" || { echo "$c" | grep -q "chrome [0-9]" && echo "$c" | grep -q "subwaysurf [0-9]" && { echo HEPSI KURULDU; exit 0; }; }
 sleep 15
done; echo "15 dk doldu"
