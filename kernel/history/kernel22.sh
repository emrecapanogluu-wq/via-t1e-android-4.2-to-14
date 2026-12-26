#!/bin/bash
# Kernel #22: writing "mem" to /sys/power/state suspends synchronously, as Android 14 expects.
set -euo pipefail
cd ~/art-t1e/kernel9
python3 - <<'P'
from pathlib import Path
p=Path('kernel/power/main.c'); s=p.read_text()
a='''		if (state == PM_SUSPEND_ON || pm_states[state].state) {
			error = 0;
			request_suspend_state(state);
		}
'''
b='''		/*
		 * Android 14 writes "mem" and expects the suspend to happen inside
		 * this write; it never writes "on". Going through early suspend
		 * left the touch interrupt off for good and made the kernel retry on
		 * its own while the suspend service slept in wakeup_count.
		 */
		if (state == PM_SUSPEND_ON) {
			request_suspend_state(state);
			error = 0;
		} else if (pm_states[state].state)
			error = pm_suspend(state);
		else
			error = -EINVAL;
'''
if a in s: p.write_text(s.replace(a,b))
assert b in p.read_text()
p=Path('drivers/external_drivers/drivers/hsu/mfd_core.c'); s=p.read_text()
a='''busy:
	pm_schedule_suspend(up->dev, cfg->idle);
'''
b='''busy:
	if (printk_ratelimit())
		dev_info(up->dev, "suspend busy: FOR %x rx dma +%d\\n",
			serial_in(up, UART_FOR),
			(up->use_dma && up->hw_type == hsu_intel) ?
			(int)(chan_readl(up->rxc, HSU_CH_D0SAR) -
				up->rxbuf.dma_addr) : -1);
	pm_schedule_suspend(up->dev, cfg->idle);
'''
if 'suspend busy: FOR' not in s:
    assert s.count(a)==1; p.write_text(s.replace(a,b))
P
export PATH=$HOME/tc/gcc49/bin:$HOME/tc/bin:$PATH KBUILD_BUILD_VERSION=22
export KBUILD_BUILD_TIMESTAMP="$(date -u '+%a %b %e %T UTC %Y')"
out=$HOME/out/t1e9
cp -n $out/.config $HOME/art-t1e/config-k21 || true
scripts/config --file $out/.config -e PM_DEBUG -e PM_ADVANCED_DEBUG -d PM_TRACE_RTC
M="make -s O=$out ARCH=i386 CROSS_COMPILE=x86_64-linux-android- CC=x86_64-linux-android-gcc-4.9.x HOSTCFLAGS=-fcommon"
yes '' | $M oldconfig > ~/log/config22.log 2>&1 || true
diff $HOME/art-t1e/config-k21 $out/.config || true
$M -j8 bzImage > ~/log/kernel22.log 2>&1 || { grep -iE 'error:|Error [12]' ~/log/kernel22.log | head; exit 1; }
grep UTS_VERSION $out/include/generated/compile.h; sha256sum $out/arch/x86/boot/bzImage
