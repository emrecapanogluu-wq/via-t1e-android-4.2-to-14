#!/bin/bash
# Kernel #24 = #23 + the Bluetooth host-wake level never refuses suspend (chip sleep mode is off).
set -euo pipefail
cd ~/art-t1e/kernel9
python3 - <<'P'
from pathlib import Path
p=Path('drivers/external_drivers/drivers/misc/bcm-lpm/bcm_bt_lpm.c'); s=p.read_text()
i=s.index('int bcm43xx_bluetooth_suspend('); j=s.index('int bcm43xx_bluetooth_resume(',i)
new='''int bcm43xx_bluetooth_suspend(struct platform_device *pdev, pm_message_t state)
{
	pr_debug("%s\\n", __func__);

	/*
	 * The chip runs with its sleep mode off (LPM_SLEEP_MODE = FALSE), so the
	 * host wake line idles high and says nothing about pending data. The
	 * UART driver refuses suspend by itself while data is in flight.
	 */
	if (bt_enabled)
		disable_irq(bt_lpm.int_host_wake);
	return 0;
}

'''
p.write_text(s[:i]+new+s[j:])
P
export PATH=$HOME/tc/gcc49/bin:$HOME/tc/bin:$PATH KBUILD_BUILD_VERSION=24
export KBUILD_BUILD_TIMESTAMP="$(date -u '+%a %b %e %T UTC %Y')"
out=$HOME/out/t1e9
make -s O=$out ARCH=i386 CROSS_COMPILE=x86_64-linux-android- CC=x86_64-linux-android-gcc-4.9.x HOSTCFLAGS=-fcommon -j8 bzImage > ~/log/kernel24.log 2>&1 || { grep -iE 'error:|Error [12]' ~/log/kernel24.log | head; exit 1; }
grep UTS_VERSION $out/include/generated/compile.h; sha256sum $out/arch/x86/boot/bzImage
