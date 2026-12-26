# FAQ

**Will this run on my tablet?**
Only the Casper VIA T1E / Ramos i9 (`redhookbay`, Intel Z2580) is covered directly.
If yours is a different device, treat this as a *method*, not a package — follow the
[porting playbook](docs/12-porting-to-another-device.md). Never flash these images on
another model.

**Can it brick my tablet?**
Yes. Everything here was done on a spare tablet whose data did not matter. The method
deliberately stays out of the signed `boot`/`recovery`/`droidboot`/IFWI, so the worst
observed case is a *recoverable* soft-brick — but only if you set up the
[recovery net](docs/03-backup-and-recovery.md) first. Flashing another device's
low-level firmware (IFWI/DnX) is the one genuinely unrecoverable mistake.

**Is it a daily driver?**
It is usable for browsing, video and light apps at **1280×800**. It is not a smooth
modern flagship — this is a 2013 dual-core with 2 GB RAM. See
[test results](docs/09-test-results.md).

**Why 1280×800 and not the native 1920×1200?**
The GPU (SGX544MP2) spends most of its budget compositing pixels. Dropping the render
resolution cut janky frames from ~24 % to ~5 %. Native resolution still works; it is
just less smooth. See [performance tuning](docs/08-performance-tuning.md).

**Does the Play Store / Google work?**
The Play Store works and installs apps. A full GApps package barely fits the 1 GiB
`system` partition, so microG + a store, or NewPipe for video, are the practical
routes. Google's apps are not redistributed here — see
[SOURCES](SOURCES.md).

**Do I need to unlock the bootloader / is there an exploit here?**
No exploit is published here. On this tablet, root came from an unsigned
`fastboot flash system` (the vendor's own fastboot path), and the custom kernel runs
via `kexec`. The bootloader step is device-specific and yours to perform. See
[root & bootloader](docs/05-root-and-bootloader.md).

**What works and what doesn't?**
Full list in [test results](docs/09-test-results.md). Short version: graphics, video,
audio, Wi-Fi, Bluetooth, touch, sleep/wake, charging and the Play Store work; standby
drain, fuel-gauge accuracy and GPS are open; cameras are experimental.

**Can I just flash the ROM zip?**
There is no ROM zip in this repo (size + redistribution). You build it from the
sources here ([building Android 14](docs/04-building-android-14.md)). The
[Releases](../../releases) page has the kernel, plus early recovery and boot images that were never run on the tablet.

**Is the published build safe to use as-is?**
It is a **bring-up/debug build** (SELinux permissive, `adb` forced on, root present).
Harden it before daily use — see [SECURITY.md](SECURITY.md).

**Why is the device called both "Casper VIA T1E" and "Ramos i9"?**
The Casper VIA T1E is a Turkish-market rebrand of the Ramos i9. Same hardware. See
[device identification](docs/01-device-identification.md).

**Was this done with AI?**
Yes — the build, port and most debugging were done with AI coding assistants,
directed by the device owner. The workflow and the (cleaned-up) prompts are in
[the AI workflow doc](docs/10-ai-workflow.md).
