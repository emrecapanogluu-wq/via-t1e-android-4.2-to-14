#!/bin/bash
# N spaced photos; lists the folder after each one, without deleting. Usage: fotosay.sh [n]
adb shell "am start -W -n com.android.camera2/com.android.camera.CameraLauncher >/dev/null; sleep 3; for i in \$(seq ${1:-4}); do input keyevent KEYCODE_CAMERA; sleep 4; echo \"\$i: \$(ls /data/media/0/Pictures | grep IMG_20261226 | tr '\n' ' ')\"; done; input keyevent KEYCODE_HOME; sleep 3; echo \"son: \$(ls /data/media/0/Pictures | grep IMG_20261226 | tr '\n' ' ')\""
