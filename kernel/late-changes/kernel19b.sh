#!/bin/bash
# Build kernel 19 after kernel19.sh has patched the tree.
set -euo pipefail
cd ~/art-t1e/kernel9
export PATH=$HOME/tc/gcc49/bin:$HOME/tc/bin:$PATH KBUILD_BUILD_VERSION=19
export KBUILD_BUILD_TIMESTAMP="$(date -u '+%a %b %e %T UTC %Y')"
out=$HOME/out/t1e9
cp $out/.config ~/art-t1e/config-k18
mk() { make -s O=$out ARCH=i386 CROSS_COMPILE=x86_64-linux-android- CC=x86_64-linux-android-gcc-4.9.x HOSTCFLAGS=-fcommon "$@"; }
mk olddefconfig
diff ~/art-t1e/config-k18 $out/.config || true
mk -j8 bzImage modules > ~/log/kernel19.log 2>&1 || { grep -E 'error:|undefined|Error [12]' ~/log/kernel19.log | head -20; exit 1; }
grep -E "warning:" ~/log/kernel19.log | grep -E "psb_drv|psb_irq|drmlfb|osfunc|pvr_sync|audit|derived_perm" | head
grep UTS_VERSION $out/include/generated/compile.h; sha256sum $out/arch/x86/boot/bzImage; echo DERLEME_TAMAM
