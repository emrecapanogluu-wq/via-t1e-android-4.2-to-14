# Run on the tablet next to yuk-dev.sh: alternate reclaim settings, 3 min each. Usage: bellek-dev.sh <blocks>
O=/data/local/tmp/bellek.log; : > $O
v() { grep "^$1 " /proc/vmstat | cut -d" " -f2; }
ayar() { case $1 in eski) echo 1 > /sys/module/vmscan/parameters/file_first; echo 85 > /proc/sys/vm/swappiness;; yeni100) echo 0 > /sys/module/vmscan/parameters/file_first; echo 100 > /proc/sys/vm/swappiness;; yeni160) echo 0 > /sys/module/vmscan/parameters/file_first; echo 160 > /proc/sys/vm/swappiness;; esac; }
set -- $(for i in $(seq $1); do echo eski yeni100 yeni160; done)
for m in $@; do ayar $m; sleep 20; a=$(v pgpgin); f=$(v pgmajfault); s=$(v pswpin); t0=$(date +%T); sleep 160
b=$(v pgpgin); g=$(v pgmajfault); r=$(v pswpin)
echo "$t0-$(date +%T) $m okuma_KB/s=$(( (b-a)/160 )) hata/s=$(( (g-f)/160 )) takas_okuma/s=$(( (r-s)/160 )) $(grep -E '^(MemAvailable|Cached|SwapFree|AnonPages)' /proc/meminfo | tr -s ' \n' ' ')" >> $O; done; echo BITTI >> $O
