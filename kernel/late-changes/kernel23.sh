#!/bin/bash
# Kernel #23 = #22 + Bluetooth UART and host-wake no longer refuse suspend for stale state.
set -euo pipefail
cd ~/art-t1e/kernel9
python3 - <<'P'
from pathlib import Path
def sub(f,a,b):
    p=Path(f); s=p.read_text()
    if b in s: return
    assert s.count(a)==1,(f,a,s.count(a)); p.write_text(s.replace(a,b))
c='drivers/external_drivers/drivers/hsu/mfd_core.c'
sub(c,'''	if (up->use_dma) {
		if (up->hw_type == hsu_intel) {
			if (chan_readl(up->rxc, HSU_CH_D0SAR) >
''','''	/* The rx buffer is mapped only while the port is open: a closed port
	 * would compare a stale DMA pointer with 0 and stay busy for ever. */
	if (up->use_dma && test_bit(flag_startup, &up->flags)) {
		if (up->hw_type == hsu_intel) {
			if (chan_readl(up->rxc, HSU_CH_D0SAR) >
''')
d='drivers/external_drivers/drivers/hsu/mfd_dma.c'
sub(d,'''	if (chan_readl(chan, HSU_CH_D0SAR) - up->rxbuf.dma_addr) {
		dev_err(up->dev, "ignore suspend for dma pointer\\n");''','''	if (test_bit(flag_startup, &up->flags) &&
	    chan_readl(chan, HSU_CH_D0SAR) - up->rxbuf.dma_addr) {
		dev_err(up->dev, "ignore suspend for dma pointer\\n");''')
b='drivers/external_drivers/drivers/misc/bcm-lpm/bcm_bt_lpm.c'
sub(b,'''	if (host_wake) {
		enable_irq(bt_lpm.int_host_wake);
		pr_err(''','''	/*
	 * With the chip's sleep mode off (LPM_SLEEP_MODE = FALSE) the line idles
	 * high and never toggles. Only an edge seen by host_wake_isr is a request.
	 */
	if (host_wake && bt_lpm.host_wake) {
		enable_irq(bt_lpm.int_host_wake);
		pr_err(''')
P
export PATH=$HOME/tc/gcc49/bin:$HOME/tc/bin:$PATH KBUILD_BUILD_VERSION=23
export KBUILD_BUILD_TIMESTAMP="$(date -u '+%a %b %e %T UTC %Y')"
out=$HOME/out/t1e9
make -s O=$out ARCH=i386 CROSS_COMPILE=x86_64-linux-android- CC=x86_64-linux-android-gcc-4.9.x HOSTCFLAGS=-fcommon -j8 bzImage > ~/log/kernel23.log 2>&1 || { grep -iE 'error:|Error [12]' ~/log/kernel23.log | head; exit 1; }
grep UTS_VERSION $out/include/generated/compile.h; sha256sum $out/arch/x86/boot/bzImage
