A="adb"; sleep 30; $A root >/dev/null; sleep 4; $A wait-for-device
$A shell 'pm list features | grep -i gles; dumpsys account 2>/dev/null | grep -oE "Accounts: [0-9]+"; cmd wifi status | grep connected | cut -c1-40; am broadcast -a android.server.checkin.CHECKIN_NOW | tail -1; ps -A -o PID,ELAPSED,NAME | grep gms'
