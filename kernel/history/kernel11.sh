#!/bin/bash
set -euo pipefail
cd ~/art-t1e/kernel9
python3 - <<'P'
from pathlib import Path
def sub(f,a,b):
    p=Path(f);s=p.read_text()
    if b in s: return
    assert s.count(a)==1,(f,a);p.write_text(s.replace(a,b))
sub('drivers/platform/x86/intel_scu_pmic.c','/* T1E firmware uses 0x87; 0xb6 makes the panel drop out */','/* keep the 0x87 set by the T1E firmware */')
f=next(Path('drivers/external_drivers').rglob('sp_ltl089cl02_vid.c'))
sub(f,'\tintel_scu_ipc_iowrite8(0x62,8);\n','\t/* PWM0CLKDIV: 8 flickers visibly below 100% duty on this kernel, 1 does not. */\n\tintel_scu_ipc_iowrite8(0x62,1);\n')
sub('drivers/input/touchscreen/ft5x0x_ts/ft5x0x_ts.c','\t//ft5x0x_ts_reset(tsdata->client, pdata->reset);\n','#ifdef CONFIG_CASPER_T1E\n\t/* the panel supply also feeds the touch controller, so it lost power */\n\tft5x0x_ts_reset(tsdata->client, pdata->reset);\n#endif\n')
P
export PATH=$HOME/tc/gcc49/bin:$HOME/tc/bin:$PATH KBUILD_BUILD_VERSION=11
export KBUILD_BUILD_TIMESTAMP="$(date -u '+%a %b %e %T UTC %Y')"
out=$HOME/out/t1e9
make -s O=$out ARCH=i386 CROSS_COMPILE=x86_64-linux-android- CC=x86_64-linux-android-gcc-4.9.x HOSTCFLAGS=-fcommon -j8 bzImage > ~/log/kernel11.log 2>&1 || { grep -iE 'error:|Error [12]' ~/log/kernel11.log | head; exit 1; }
grep UTS_VERSION $out/include/generated/compile.h
diff -ru --no-dereference $HOME/src/t00f/kernel/asus/T00F . -x '*.o' -x .git > ~/art-t1e/kernel11.patch || true
sha256sum $out/arch/x86/boot/bzImage; wc -l ~/art-t1e/kernel11.patch
