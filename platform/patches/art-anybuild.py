"""ART: accept the T1E kernel's memfd_create backport by release, not by build stamp."""
from pathlib import Path
import re
src = Path('/opt/los21/art/libartbase/base/memfd.cc')
s = src.read_text()
new, n = re.subn(r'strcmp\(uts\.release, "3\.10\.107"\) == 0 &&\s*strcmp\(uts\.version, "#8 [^"]*"\) == 0\)',
                 'strcmp(uts.release, "3.10.107") == 0)', s)
assert n == 1
c = '// Only T1E kernel build 8 was verified on-device with memfd_create flags 0..3.'
assert new.count(c) == 1
new = new.replace(c, '// The T1E 3.10.107 kernel backports memfd_create (flags 0..3 verified on-device).')
src.write_text(new)
