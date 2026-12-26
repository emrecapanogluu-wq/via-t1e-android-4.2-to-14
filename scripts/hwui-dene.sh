#!/bin/bash
# Try a libhwui build live: bind-mount it and restart the framework (undone by reboot). Usage: hwui-dene.sh <file.so|stock>
A="adb"
$A shell 'stop; sleep 2; umount /system/lib/libhwui.so 2>/dev/null; rm -rf /data/system/package_cache/*; mkdir -p /data/misc/trace/hwui; chmod 777 /data/misc/trace /data/misc/trace/hwui'
if [ "$1" != stock ]; then $A push "$1" /data/local/tmp/libhwui.so | tail -1; $A shell 'chmod 644 /data/local/tmp/libhwui.so; chcon u:object_r:system_lib_file:s0 /data/local/tmp/libhwui.so; mount -o bind /data/local/tmp/libhwui.so /system/lib/libhwui.so'; fi
$A shell 'setprop sys.boot_completed 0; start'; for i in $(seq 45); do sleep 2; [ "$($A shell getprop sys.boot_completed | tr -d '\r')" = 1 ] && break; done
$A shell 'sha256sum /system/lib/libhwui.so; getprop sys.boot_completed; uptime'
