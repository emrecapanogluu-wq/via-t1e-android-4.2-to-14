#!/bin/bash
# Interleaved A/B of SurfaceFlinger scheduling (all live, lost on reboot). Usage: ab-sched.sh <tag> <pairs>
A="adb shell"
eski() { $A 'chrt -o -p $(pidof surfaceflinger) 0; echo 0 > /dev/cpuctl/foreground/cpu.rt_runtime_us; echo 0 > /dev/cpuctl/top-app/cpu.rt_runtime_us; echo 0-1 > /dev/cpuset/system-background/cpus; for g in top-app foreground background; do echo 1024 > /dev/cpuctl/$g/cpu.shares; done'; }
yeni() { $A 'echo 700000 > /dev/cpuctl/foreground/cpu.rt_runtime_us; echo 150000 > /dev/cpuctl/top-app/cpu.rt_runtime_us; echo 0-3 > /dev/cpuset/system-background/cpus; echo 8192 > /dev/cpuctl/top-app/cpu.shares; echo 4096 > /dev/cpuctl/foreground/cpu.shares; echo 102 > /dev/cpuctl/background/cpu.shares; chrt -o -p $(pidof surfaceflinger) 0'; }
fifo() { yeni; $A 'chrt -f -p $(pidof surfaceflinger) 2'; }
# two endless loops in the background group = a repeatable background load
yuk() { $A 'for i in 1 2; do nohup sh -c "echo \$\$ > /dev/cpuctl/background/tasks; echo \$\$ > /dev/cpuset/background/tasks; echo \$\$ >> /data/local/tmp/yuk.pid; while :; do :; done" >/dev/null 2>&1 & done'; }
yukdur() { $A 'kill $(cat /data/local/tmp/yuk.pid); rm /data/local/tmp/yuk.pid'; }
durum() { $A 'P=$(pidof surfaceflinger); echo "  [sf $(chrt -p $P | head -1 | sed "s/.*: //") cpus=$(cat /dev/cpuset/system-background/cpus) maxfreq=$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_max_freq) load=$(cut -d" " -f1 /proc/loadavg) $(dumpsys SurfaceFlinger | grep -iE "missed frame count" | tr -s "\n " " ")]"' | tr -d '\r'; }
trap yukdur EXIT; yuk
for n in $(seq $2); do for m in eski yeni fifo; do $m; durum; bash olc.sh "$1-$m-$n" | grep -v gburst; durum; done; done
