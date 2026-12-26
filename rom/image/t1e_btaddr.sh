#!/system/bin/sh
# This tablet has no factory Bluetooth address: derive a stable, locally administered one.
f=/data/vendor/t1e/bd_addr.conf
[ -s $f ] && exit 0
s=$(cat /factory/wifi/mac.txt /proc/cmdline 2>/dev/null | sha256sum)
umask 022
echo "02:$(echo $s | cut -c1-2):$(echo $s | cut -c3-4):$(echo $s | cut -c5-6):$(echo $s | cut -c7-8):$(echo $s | cut -c9-10)" > $f.tmp && chown bluetooth:bluetooth $f.tmp && mv $f.tmp $f
