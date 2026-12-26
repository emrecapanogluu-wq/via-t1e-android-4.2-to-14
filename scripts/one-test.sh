#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
device() { adb "$@"; }
device shell 'grep "^/dev/block/mmcblk0p8 /tmp/os " /proc/mounts && test -f /tmp/os/a14/system.sqfs'
device push build/boot-test.img /tmp/os/a14/trial.img
h=$(shasum -a 256 build/boot-test.img | awk '{print $1}')
device shell "set -e; cd /tmp/os/a14; sha256sum trial.img | grep ^$h; sha256sum recovery-ramdisk.img | grep ^834287f3c2a7e33cb6f81583bd72465abe18ccc8cee90999b6f7ffa19502ea25; cp recovery-ramdisk.img next-recovery.img; chmod 644 trial.img next-recovery.img; mv trial.img ramdisk.img; sync; cd /; umount /tmp/os; e2fsck -fn /dev/block/mmcblk0p8"
device shell dmesg > "$(date +%H%M%S)-pre.log"
device reboot
sleep 4
bash izle.sh
