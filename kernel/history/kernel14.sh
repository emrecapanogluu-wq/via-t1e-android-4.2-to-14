#!/bin/bash
set -euo pipefail
cd ~/art-t1e/kernel9
python3 - <<'P'
p="net/socket.c";s=open(p).read()
o="""	if (unlikely(!sock->ops->splice_read))
		return -EINVAL;
"""
n="""	if (unlikely(!sock->ops->splice_read)) {
		/* Unix sockets: copy, as Android's FileUtils expects.
		 * sock_aio_read() only accepts position 0. */
		loff_t pos = 0;

		return default_file_splice_read(file, &pos, pipe, len, flags);
	}
"""
assert s.count(o)==1; open(p,"w").write(s.replace(o,n))
P
export PATH=$HOME/tc/gcc49/bin:$HOME/tc/bin:$PATH KBUILD_BUILD_VERSION=14
export KBUILD_BUILD_TIMESTAMP="$(date -u '+%a %b %e %T UTC %Y')"
out=$HOME/out/t1e9
mk() { make -s O=$out ARCH=i386 CROSS_COMPILE=x86_64-linux-android- CC=x86_64-linux-android-gcc-4.9.x HOSTCFLAGS=-fcommon "$@"; }
cp ~/art-t1e/config12 $out/.config; mk olddefconfig 2>/dev/null; grep CONFIG_HZ= $out/.config
mk -j8 bzImage modules > ~/log/kernel14.log 2>&1 || { grep -E 'error:|undefined|Error [12]' ~/log/kernel14.log | head -20; exit 1; }
grep UTS_VERSION $out/include/generated/compile.h; sha256sum $out/arch/x86/boot/bzImage
