#!/bin/bash
set -euo pipefail
cd ~/art-t1e/kernel9
python3 - <<'P'
from pathlib import Path
p=Path('drivers/external_drivers/intel_media/display/pnw/drv/sp_ltl089cl02_vid.c');s=p.read_text()
if 'keep_vdd' not in s:
    a='struct drm_display_mode *ltl089cl02_vid_get_config_mode(void);\n'
    assert s.count(a)==1
    s=s.replace(a,'''/*
 * Switching the panel supply (gpio 86) on makes the eMMC lose its state:
 * the next command times out and the card must be reset, with whatever was
 * in its write cache lost. Keep the supply on while the screen is off.
 */
static bool keep_vdd = true;
module_param(keep_vdd, bool, 0644);
MODULE_PARM_DESC(keep_vdd, "Keep the panel supply on while the screen is off");

'''+a)
    b='        gpio_direction_output(0x56,0);\n'
    assert s.count(b)==1
    s=s.replace(b,'\tif (!keep_vdd)\n\t\tgpio_direction_output(0x56,0);\n')
    if '#include <linux/module.h>' not in s:
        i=s.index('#include'); s=s[:i]+'#include <linux/module.h>\n#include <linux/moduleparam.h>\n'+s[i:]
    p.write_text(s)
P
export PATH=$HOME/tc/gcc49/bin:$HOME/tc/bin:$PATH KBUILD_BUILD_VERSION=20
export KBUILD_BUILD_TIMESTAMP="$(date -u '+%a %b %e %T UTC %Y')"
out=$HOME/out/t1e9
make -s O=$out ARCH=i386 CROSS_COMPILE=x86_64-linux-android- CC=x86_64-linux-android-gcc-4.9.x HOSTCFLAGS=-fcommon -j8 bzImage > ~/log/kernel20.log 2>&1 || { grep -iE 'error:|Error [12]' ~/log/kernel20.log | head; exit 1; }
grep UTS_VERSION $out/include/generated/compile.h; grep -n "keep_vdd" drivers/external_drivers/intel_media/display/pnw/drv/sp_ltl089cl02_vid.c; grep "keep_vdd" $out/System.map | head -3
sha256sum $out/arch/x86/boot/bzImage
