---
name: Problem report
about: Something doesn't work on the tablet
labels: bug
---

<!-- Please read FAQ.md and docs/ first. Never post per-device secrets:
     serial numbers, MAC addresses, or factory/config partition dumps. -->

**Device**
- Model / rebrand (e.g. Casper VIA T1E = Ramos i9):
- Is it the exact `redhookbay` / Z2580 board? yes / no / unsure

**Build**
- Built from source, or used a Release image? (which commit / tag)
- Kernel / recovery / boot image versions:

**What happened**
A clear description of the problem and when it occurs (first boot, after sleep, under load, …).

**Expected**
What you expected instead.

**Logs**
Attach `adb logcat` and/or kernel `dmesg` from the moment it fails.
Confirm `adb root` succeeded first (otherwise logs come back empty).

**Stage reached**
stock / recovery / kexec temp boot / installed system
