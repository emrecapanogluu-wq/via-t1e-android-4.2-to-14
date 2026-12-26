#!/bin/bash
# Automated feature test over ADB. Each line: PASS/FAIL/INFO name detail. Usage: tamtest.sh <part>  (stab|ui|media|net)
cd .; A="adb"
pids() { $A shell 'echo sf=$(pidof surfaceflinger) ss=$(pidof system_server)' | tr -d '\r'; }
B=$(pids); r() { echo "$1 $2: $3"; }
$A shell 'svc power stayon true; input keyevent KEYCODE_WAKEUP; sleep 1; wm dismiss-keyguard; sleep 1'
case $1 in
stab) bash waketest.sh 6; bash uitest.sh 3;;
ui)
  # brightness: sysfs must follow the Android setting over the full range
  $A shell 'settings put system screen_brightness_mode 0; for b in 10 128 255 102; do settings put system screen_brightness $b; sleep 1; echo "INFO brightness set=$b panel=$(cat /sys/class/backlight/psb-bl/brightness)/100"; done'
  # keyboard: must be shown for a text field and the typed text must arrive
  $A shell 'am start -W -a android.settings.SETTINGS >/dev/null; sleep 2; am start -a android.settings.APP_SEARCH_SETTINGS >/dev/null 2>&1; sleep 3; dumpsys input_method | grep -E "mInputShown|mCurId="; echo "ime pid=$(pidof com.android.inputmethod.latin)"'
  $A exec-out screencap -p > test-klavye.png
  $A shell 'input keyevent KEYCODE_BACK; input keyevent KEYCODE_HOME
   settings put system accelerometer_rotation 0
   for o in 1 2 3 0; do settings put system user_rotation $o; sleep 2; echo "INFO rotation want=$o got=$(dumpsys window displays | grep -oE "mCurrentRotation=[A-Z_0-9]+" | head -1)"; done; settings put system accelerometer_rotation 1
   for a in com.android.settings/.Settings com.android.settings/.wifi.WifiSettings; do am force-stop com.android.settings; am start -W -n $a | grep -E "TotalTime|Error"; done';;
media)
  $A shell 'ls -la /dev/ion; f=$(ls /system/media/audio/ringtones/*.ogg /system/product/media/audio/ringtones/*.ogg 2>/dev/null | head -1); echo "file $f"; cp $f /sdcard/Music/t.ogg; cmd media_session volume --stream 3 --set 8 >/dev/null; am start -a android.intent.action.VIEW -d file:///sdcard/Music/t.ogg -t audio/ogg >/dev/null 2>&1; sleep 4; dumpsys media.audio_flinger | grep -E "Standby:|Hardware status|Frames written" | head -4; cat /proc/asound/card*/pcm*p/sub0/status | grep -E "state|hw_ptr" | head; screencap -p /sdcard/s.png; ls -la /sdcard/s.png; rm /sdcard/s.png';;
net)
  $A shell 'cmd wifi set-wifi-enabled enabled; sleep 4; cmd wifi start-scan >/dev/null; sleep 4; echo "INFO wifi networks=$(cmd wifi list-scan-results | tail -n +2 | wc -l)"; cmd bluetooth_manager enable; sleep 8; dumpsys bluetooth_manager 2>/dev/null | grep -E "enabled:|state:|address:" | head -3 | sed "s/address: .*/address: set/"; echo "bt pid=$(pidof com.android.bluetooth)"';;
esac
E2=$(pids); [ "$B" = "$E2" ] && r PASS "$1-no-restart" "$B" || r FAIL "$1-no-restart" "$B -> $E2"
