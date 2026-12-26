#!/bin/bash
set -euo pipefail
sed -n 107,200p /opt/los21/system/memory/libdmabufheap/BufferAllocator.cpp
cd ~/art-t1e/kernel9
cat > drivers/staging/android/ion/ion_t1e.c <<'C'
/* Casper T1E: one page-based system heap, used by Android software codecs. */
#include <linux/err.h>
#include <linux/init.h>
#include <linux/kernel.h>
#include "ion.h"
#include "ion_priv.h"

static int __init ion_t1e_init(void)
{
	static struct ion_platform_heap data = {
		.type = ION_HEAP_TYPE_SYSTEM,
		.id = ION_HEAP_TYPE_SYSTEM,
		.name = "system",
	};
	struct ion_device *idev;
	struct ion_heap *heap;

	idev = ion_device_create(NULL);
	if (IS_ERR_OR_NULL(idev))
		return idev ? PTR_ERR(idev) : -ENOMEM;
	heap = ion_heap_create(&data);
	if (IS_ERR_OR_NULL(heap)) {
		ion_device_destroy(idev);
		return heap ? PTR_ERR(heap) : -ENOMEM;
	}
	ion_device_add_heap(idev, heap);
	pr_info("ion: T1E system heap registered\n");
	return 0;
}
device_initcall(ion_t1e_init);
C
# The camera driver has an incomplete ION path; keep it off.
grep -rl "CONFIG_ION\b" drivers/external_drivers/camera | xargs -r sed -i "s/CONFIG_ION\b/CONFIG_ATOMISP_ION/g"
m=drivers/staging/android/ion/Makefile
grep -q ion_t1e $m || echo 'obj-$(CONFIG_CASPER_T1E) += ion_t1e.o' >> $m
grep -n "ion" drivers/staging/android/Makefile drivers/staging/android/Kconfig
export PATH=$HOME/tc/gcc49/bin:$HOME/tc/bin:$PATH KBUILD_BUILD_VERSION=12
export KBUILD_BUILD_TIMESTAMP="$(date -u '+%a %b %e %T UTC %Y')"
out=$HOME/out/t1e9
mk() { make -s O=$out ARCH=i386 CROSS_COMPILE=x86_64-linux-android- CC=x86_64-linux-android-gcc-4.9.x HOSTCFLAGS=-fcommon "$@"; }
cp $out/.config ~/art-t1e/config11
scripts/config --file $out/.config -e ION; mk olddefconfig 2>/dev/null; diff ~/art-t1e/config11 $out/.config || true
mk -j8 bzImage modules > ~/log/kernel12.log 2>&1 || { grep -E 'error:|undefined|Error [12]' ~/log/kernel12.log | head -20; exit 1; }
grep UTS_VERSION $out/include/generated/compile.h; sha256sum $out/arch/x86/boot/bzImage; grep ion_t1e $out/System.map
