#!/bin/bash
# Stock-comparison fixes: headset edges, battery status, ION log flood, BT power pin (needs A1026=n)
set -euo pipefail
cd ~/art-t1e/kernel9
for p in ../fark/p/0[1-4]*.patch; do patch -p1 --dry-run < $p >/dev/null; done
for p in ../fark/p/0[1-4]*.patch; do patch -p1 < $p; done
export PATH=$HOME/tc/gcc49/bin:$HOME/tc/bin:$PATH KBUILD_BUILD_VERSION=18
export KBUILD_BUILD_TIMESTAMP="$(date -u '+%a %b %e %T UTC %Y')"
out=$HOME/out/t1e9
cp $out/.config ~/art-t1e/config-k17
sed -i 's/^CONFIG_A1026=y$/# CONFIG_A1026 is not set/' $out/.config
mk() { make -s O=$out ARCH=i386 CROSS_COMPILE=x86_64-linux-android- CC=x86_64-linux-android-gcc-4.9.x HOSTCFLAGS=-fcommon "$@"; }
mk olddefconfig
diff ~/art-t1e/config-k17 $out/.config || true
mk -j8 bzImage modules > ~/log/kernel18.log 2>&1 || { grep -E 'error:|undefined|Error [12]' ~/log/kernel18.log | head -20; exit 1; }
grep UTS_VERSION $out/include/generated/compile.h; sha256sum $out/arch/x86/boot/bzImage
