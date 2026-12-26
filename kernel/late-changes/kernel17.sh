#!/bin/bash
set -euo pipefail
cd ~/art-t1e/kernel9
python3 - <<'P'
import re
p='arch/x86/mm/pgtable_32.c';s=open(p).read()
i=s.index('static int __init parse_vmalloc'); j=s.index('return 0;',i)
print(s[i:j+20])
assert 'T1E' not in s
new='''	/*
	 * T1E: the boot chain passes vmalloc=172M, but binder maps about 2 MB per
	 * app process here and Android 14 runs out of it with a few apps open.
	 */
	__VMALLOC_RESERVE = max_t(unsigned long, __VMALLOC_RESERVE, 400UL << 20);
	'''
s=s[:j].rstrip('\t')+new+s[j:]; open(p,'w').write(s)
P
export PATH=$HOME/tc/gcc49/bin:$HOME/tc/bin:$PATH KBUILD_BUILD_VERSION=17
export KBUILD_BUILD_TIMESTAMP="$(date -u '+%a %b %e %T UTC %Y')"
out=$HOME/out/t1e9
mk() { make -s O=$out ARCH=i386 CROSS_COMPILE=x86_64-linux-android- CC=x86_64-linux-android-gcc-4.9.x HOSTCFLAGS=-fcommon "$@"; }
mk -j8 bzImage modules > ~/log/kernel17.log 2>&1 || { grep -E 'error:|undefined|Error [12]' ~/log/kernel17.log | head -20; exit 1; }
grep UTS_VERSION $out/include/generated/compile.h; sha256sum $out/arch/x86/boot/bzImage
