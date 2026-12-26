#!/bin/bash
set -euo pipefail
cd ~/art-t1e/kernel9
for f in kernel/audit.c fs/sdcardfs/derived_perm.c; do cp -n $f $f.k19; done
for p in 01-vsync-irq-timestamp 02-highpri-display-workqueues 03-pvr-page-pool 04-atom-usercopy-kconfig; do
  patch -p1 --dry-run -s < ~/art-t1e/surucu/$p.patch; patch -p1 -b -z .k19 -s < ~/art-t1e/surucu/$p.patch; echo "ok $p"; done
python3 - <<'P'
p='kernel/audit.c'; s=open(p).read()
a='static int	audit_initialized;'; assert s.count(a)==1
s=s.replace(a,'''/*
 * T1E: SELinux is permissive here, so every denial became a log line and logd
 * spent CPU on thousands of them. Off unless booted with audit=1.
 */
static int	audit_initialized = AUDIT_DISABLED;''')
a='''	if (!audit_default)
		audit_initialized = AUDIT_DISABLED;
'''; assert s.count(a)==1
s=s.replace(a,'''	if (!audit_default)
		audit_initialized = AUDIT_DISABLED;
	else if (audit_initialized == AUDIT_DISABLED)
		audit_initialized = AUDIT_UNINITIALIZED;
''')
open(p,'w').write(s)
p='fs/sdcardfs/derived_perm.c'; s=open(p).read()
a='WARN(depth > 3,'; assert s.count(a)==1
open(p,'w').write(s.replace(a,'WARN_ONCE(depth > 3,'))
P
grep -n "define AUDIT_DISABLED\|define AUDIT_UNINIT\|define AUDIT_INITIALIZED" kernel/audit.c
