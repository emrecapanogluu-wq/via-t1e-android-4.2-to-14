#!/system/bin/sh
# Choose what the next boot starts. t1e_init swaps next-recovery.img in at every Android start, so a
# boot that never becomes healthy falls back to recovery by itself.
# Usage: t1e_boot.sh healthy | shutdown | android | recovery
M=/dev/t1e_os
F=/dev/.t1e_recovery  # an explicit choice of recovery wins until the next boot
log() { echo "t1e_boot: $*" > /dev/kmsg; }
arm() {
  mkdir -p $M && mount -t ext4 -o ro,noatime /dev/block/mmcblk0p8 $M && mount -o remount,rw $M || { log "mount failed"; return 1; }
  ( cd $M/a14 && [ -s android.img ] && [ -s recovery.img ] || exit 1
    if [ $1 = android ]; then
      # The fallback must be in place before Android is selected.
      ln -f recovery.img next.tmp && mv -f next.tmp next-recovery.img && sync &&
      ln -f android.img boot.tmp && mv -f boot.tmp ramdisk.img
    else
      ln -f recovery.img boot.tmp && mv -f boot.tmp ramdisk.img && rm -f next-recovery.img
    fi && sync && cmp ramdisk.img $1.img )
  r=$?; rm -f $M/a14/next.tmp $M/a14/boot.tmp
  mount -o remount,ro $M; umount $M; rmdir $M
  [ $r = 0 ] && log "next boot: $1" || log "selection of $1 failed"
  return $r
}
case $1 in
  healthy)
    a="$(pidof surfaceflinger) $(pidof system_server)"; sleep 60
    [ "$a" = "$(pidof surfaceflinger) $(pidof system_server)" ] && [ "$(echo $a | wc -w)" = 2 ] || { log "not healthy, recovery stays next"; exit 1; }
    [ -e $F ] || arm android;;
  shutdown)
    [ -e $F ] && exit 0
    case "$(getprop sys.powerctl)" in *recovery*) arm recovery;; *) [ "$(getprop sys.boot_completed)" = 1 ] && arm android;; esac;;
  recovery) touch $F; arm recovery;;
  android) rm -f $F; arm android;;
  *) echo "usage: $0 healthy|shutdown|android|recovery"; exit 2;;
esac
