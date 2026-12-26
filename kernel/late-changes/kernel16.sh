#!/bin/bash
set -euo pipefail
cd ~/art-t1e/kernel9
python3 - <<'P'
p='sound/soc/intel/board/ctp_common.c';s=open(p).read()
o='int ctp_amp_event(struct snd_soc_dapm_widget *w,'
assert s.count(o)==1 and 'T1E_AMP_GPIO' not in s
new='''/*
 * The Casper T1E powers its speaker amplifier from GPIO 114. The stock kernel
 * picks this path when the board pins 72/77/76/79 read 5 or 10 and selects the
 * gain mode with three rising edges, 2 us apart.
 */
#define T1E_AMP_GPIO	114

static bool t1e_amp_present(void)
{
	static const int pins[] = { 72, 77, 76, 79 };
	static int version = -1;
	int i, v = 0;

	if (version >= 0)
		return version == 5 || version == 10;
	for (i = 0; i < ARRAY_SIZE(pins); i++) {
		lnw_gpio_set_alt(pins[i], 0 /* plain GPIO */);
		if (gpio_request_one(pins[i], GPIOF_IN, "board_version")) {
			pr_err("board version pin %d is busy\\n", pins[i]);
			return false;
		}
		v = v << 1 | !!gpio_get_value(pins[i]);
		gpio_free(pins[i]);
	}
	if (v == 5 || v == 10) {
		lnw_gpio_set_alt(T1E_AMP_GPIO, 0 /* plain GPIO */);
		if (gpio_request_one(T1E_AMP_GPIO, GPIOF_OUT_INIT_LOW, "audio_amp")) {
			pr_err("speaker amplifier pin is busy\\n");
			return false;
		}
	}
	version = v;
	pr_info("audio board version %d\\n", v);
	return version == 5 || version == 10;
}

static void t1e_amp_set(bool on)
{
	unsigned long flags;
	int i;

	gpio_set_value(T1E_AMP_GPIO, 0);
	if (!on)
		return;
	udelay(500);
	local_irq_save(flags);
	for (i = 0; i < 3; i++) {
		gpio_set_value(T1E_AMP_GPIO, 0);
		udelay(2);
		gpio_set_value(T1E_AMP_GPIO, 1);
		udelay(2);
	}
	local_irq_restore(flags);
}

'''
s=s.replace(o,new+o)
b=s.index('{',s.index(o)); k='\tint ret;\n'
i=s.index(k,b); s=s[:i+len(k)]+'\n\tif (t1e_amp_present()) {\n\t\tt1e_amp_set(SND_SOC_DAPM_EVENT_ON(event));\n\t\treturn 0;\n\t}\n'+s[i+len(k):]
for h in ('#include <linux/gpio.h>','#include <linux/delay.h>','#include <linux/lnw_gpio.h>'):
    if h not in s: j=s.index('#include'); s=s[:j]+h+'\n'+s[j:]
open(p,'w').write(s)
P
export PATH=$HOME/tc/gcc49/bin:$HOME/tc/bin:$PATH KBUILD_BUILD_VERSION=16
export KBUILD_BUILD_TIMESTAMP="$(date -u '+%a %b %e %T UTC %Y')"
out=$HOME/out/t1e9
mk() { make -s O=$out ARCH=i386 CROSS_COMPILE=x86_64-linux-android- CC=x86_64-linux-android-gcc-4.9.x HOSTCFLAGS=-fcommon "$@"; }
mk -j8 bzImage modules > ~/log/kernel16.log 2>&1 || { grep -E 'error:|undefined|Error [12]' ~/log/kernel16.log | head -20; exit 1; }
grep -A3 "ctp_common.c.*warning" ~/log/kernel16.log | head || true; grep UTS_VERSION $out/include/generated/compile.h; sha256sum $out/arch/x86/boot/bzImage
