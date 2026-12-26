#!/bin/bash
set -euo pipefail
cd ~/art-t1e/kernel9
patch -p1 --dry-run < ~/art-t1e/kernel-cam.patch && patch -p1 < ~/art-t1e/kernel-cam.patch
export PATH=$HOME/tc/gcc49/bin:$HOME/tc/bin:$PATH KBUILD_BUILD_VERSION=15
export KBUILD_BUILD_TIMESTAMP="$(date -u '+%a %b %e %T UTC %Y')"
out=$HOME/out/t1e9
mk() { make -s O=$out ARCH=i386 CROSS_COMPILE=x86_64-linux-android- CC=x86_64-linux-android-gcc-4.9.x HOSTCFLAGS=-fcommon "$@"; }
:
mk -j8 bzImage modules > ~/log/kernel15.log 2>&1 || { grep -E 'error:|undefined|Error [12]' ~/log/kernel15.log | head -20; exit 1; }
grep UTS_VERSION $out/include/generated/compile.h; sha256sum $out/arch/x86/boot/bzImage
