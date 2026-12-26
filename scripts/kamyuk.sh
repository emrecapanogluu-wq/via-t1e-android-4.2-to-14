#!/bin/bash
# kamhiz.sh while six busy loops compete for the CPU. Usage: kamyuk.sh <label> [n]
A="adb"
$A shell 'for i in 1 2 3 4 5 6; do (timeout 60 sh -c "while :; do :; done" &) ; done'
bash "$(dirname "$0")/kamhiz.sh" "$1" "${2:-6}"
$A shell 'pkill -f "while :; do :; done"; logcat -d -b main | grep -c "start V4L2 streaming"'
