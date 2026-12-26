#!/bin/bash
set -euo pipefail
cd ~/art-t1e/kernel9
python3 - <<'P'
from pathlib import Path
p=Path('drivers/platform/x86/intel_scu_pmic.c');s=p.read_text()
a="\t// write 0xb6 to VCC122AON control register for power consumption issue\n"
b='\telse     dev_info(&rpdev->dev, "Set VCC122AON to default value (0xb6)\\n");\n'
if 'CONFIG_CASPER_T1E' not in s:
    assert s.count(a)==1 and s.count(b)==1
    s=s.replace(a,"#ifndef CONFIG_CASPER_T1E /* T1E firmware uses 0x87; 0xb6 makes the panel drop out */\n"+a).replace(b,b+"#endif\n")
    p.write_text(s)
P
export PATH=$HOME/tc/gcc49/bin:$HOME/tc/bin:$PATH KBUILD_BUILD_VERSION=10
export KBUILD_BUILD_TIMESTAMP="$(date -u '+%a %b %e %T UTC %Y')"
out=$HOME/out/t1e9
make -s O=$out ARCH=i386 CROSS_COMPILE=x86_64-linux-android- CC=x86_64-linux-android-gcc-4.9.x HOSTCFLAGS=-fcommon -j8 bzImage modules > ~/log/kernel10.log 2>&1 || { grep -iE 'error:|Error [12]' ~/log/kernel10.log | head; exit 1; }
grep UTS_VERSION $out/include/generated/compile.h
sed -n '400,416p' drivers/platform/x86/intel_scu_pmic.c
grep -n -A45 'late_resume(struct' drivers/input/touchscreen/ft5x0x_ts/ft5x0x_ts.c | head -90
sha256sum $out/arch/x86/boot/bzImage
