#!/bin/bash
set -euo pipefail
cd ~/art-t1e/kernel9
python3 - <<'P'
import re
from pathlib import Path
p=Path('mm/vmscan.c');s=p.read_text()
if 'file_first' not in s:
    a='static void get_scan_count(struct lruvec *lruvec, struct scan_control *sc,\n'
    assert s.count(a)==1
    i=s.index(a); j=s.rfind('/*',0,i)
    s=s[:j]+'''/*
 * The stock rule reclaims only file pages while the inactive file list is the
 * longer one. With zram as swap that evicts code that must be read back from
 * eMMC while most of the swap stays empty. 1 restores the stock rule.
 */
static bool file_first;
module_param(file_first, bool, 0644);

'''+s[j:]
    b='\tif (!inactive_file_is_low(lruvec)) {\n\t\tscan_balance = SCAN_FILE;'
    assert s.count(b)==1
    s=s.replace(b,'\tif (file_first && !inactive_file_is_low(lruvec)) {\n\t\tscan_balance = SCAN_FILE;')
    if '#include <linux/moduleparam.h>' not in s: s=s.replace('#include <linux/mm.h>\n','#include <linux/mm.h>\n#include <linux/moduleparam.h>\n',1)
    p.write_text(s)
p=Path('kernel/sysctl.c');s=p.read_text()
i=s.index('.data		= &vm_swappiness'); j=s.index('},',i); blk=s[i:j]
if 'one_hundred' in blk:
    s=s[:i]+blk.replace('&one_hundred','&two_hundred')+s[j:]
    assert s.count('static int one_hundred = 100;\n')==1
    s=s.replace('static int one_hundred = 100;\n','static int one_hundred = 100;\nstatic int two_hundred = 200;\n')
    p.write_text(s)
P
grep -n "file_first" mm/vmscan.c; grep -n "two_hundred" -B7 kernel/sysctl.c | tail -9; grep -rn "swappiness" --include=*.c mm/memcontrol.c | grep -n "100" || true
export PATH=$HOME/tc/gcc49/bin:$HOME/tc/bin:$PATH KBUILD_BUILD_VERSION=21
export KBUILD_BUILD_TIMESTAMP="$(date -u '+%a %b %e %T UTC %Y')"
out=$HOME/out/t1e9
make -s O=$out ARCH=i386 CROSS_COMPILE=x86_64-linux-android- CC=x86_64-linux-android-gcc-4.9.x HOSTCFLAGS=-fcommon -j8 bzImage > ~/log/kernel21.log 2>&1 || { grep -iE 'error:|Error [12]' ~/log/kernel21.log | head; exit 1; }
grep UTS_VERSION $out/include/generated/compile.h; sha256sum $out/arch/x86/boot/bzImage
