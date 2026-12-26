#!/bin/bash
A="adb"
$A root; sleep 3; $A wait-for-device
$A shell 'uname -v; dumpsys package com.google.android.gms | grep -E "SAFETY_CENTER.*granted|RENOUNCE_PERM.*granted|versionName"; ps -A -o PID,ELAPSED,RSS,NAME | grep -E "gms|gsf"; pgrep -l "dex2oat|odrefresh"; uptime; cat /sys/class/thermal/thermal_zone*/temp | tr "\n" " "; cmd wifi status | grep connected | cut -c1-50'
