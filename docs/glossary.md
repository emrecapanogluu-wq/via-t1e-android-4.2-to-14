# Glossary

Plain-language explanations of the terms used throughout this project. If you're new
to Android porting, read this first.

**Android / AOSP / LineageOS** — AOSP is the open-source Android. LineageOS is a
community distribution built from it. "LineageOS 21" here = Android 14.

**Bootloader** — the small program that runs first at power-on and decides what to
boot. On this tablet it's Intel's **`droidboot`**. It is **locked** and **signed**:
it only trusts images carrying the manufacturer's signature.

**`fastboot`** — a mode (and PC tool) for talking to the bootloader: flashing
partitions, rebooting, etc. `fastboot flash X img` writes `img` to partition `X`.
`fastboot boot img` would RAM-boot an image without flashing — but it is **disabled
("stubbed")** on this tablet.

**`adb`** — Android Debug Bridge: the PC tool for talking to a *running* Android (or
recovery) — shell, push/pull files, read logs. `adb root` restarts the bridge with
root so you can read `dmesg`.

**Root** — having superuser (`uid=0`) access on the running system, so you can read
and change anything. Here, root on the stock system was obtained by flashing a
`system` image containing a `setuid su` binary.

**Kernel / `bzImage`** — the core of the OS that talks to hardware. `bzImage` is the
compiled x86 kernel file. The kernel contains the **drivers** for the panel, touch,
Wi-Fi, etc. — which is why the screen only works with *our* kernel.

**Driver** — kernel code for one piece of hardware (e.g. the `ft5x0x` touch driver).

**`kexec`** — a Linux mechanism that lets one kernel **load and jump into another
kernel** without a full reboot. We use it to start our custom Android 14 kernel from
a recovery, since the locked bootloader won't boot an unsigned `boot` partition.

**`boot` / `recovery` / `system` / `data` partitions** — storage regions. `boot`
holds the kernel+ramdisk (signed here — we never write it). `recovery` is a minimal
maintenance system. `system` holds Android itself. `data` holds your apps and files.

**IFWI / DnX / SoftFuse** — Intel's **low-level firmware** (think BIOS-level). It is
**board-specific** and the one thing that can **permanently brick** the device if you
flash the wrong one. We never touch it.

**OSIP** — Intel's boot-image format (a `$OS$` header + the image), used instead of
the standard Android boot-image format on these tablets.

**Ramdisk** — a small in-memory filesystem the kernel mounts at start (contains
`init` and early scripts). Note: the ramdisk does **not** contain display/touch
drivers — the kernel does.

**SoC** — System-on-Chip: the main processor package. Ours is the **Intel Atom
Z2580 "Clover Trail+"** (x86). The reference board Intel built around it is called
**`redhookbay`**.

**GPU / SGX544 / PowerVR / DDK** — the graphics processor (Imagination PowerVR
SGX544MP2) and its driver kit (DDK). "Hardware graphics" means the GPU composites the
screen; the slow alternative is a software renderer.

**Houdini** — Intel's translator that lets **ARM** apps run on this **x86** chip.

**`vmalloc`** — a kernel virtual-memory region; too small a reservation starved
Android's `binder` and crashed apps (we raised it).

**S3 / deep sleep / suspend / S0ix** — low-power states. **S3** is true suspend
(almost everything off). Getting the tablet to reach S3 reliably was a chunk of the
work.

**squashfs / LZ4 / gzip** — read-only compressed filesystem formats. The Android
`system` image is a squashfs so it fits the 1 GiB partition.

**OTA / updater / `releasetools`** — the flashable-zip machinery. We built ours so it
writes **only `system`**, never `boot`/`recovery`.

**GApps / GMS / Play Store** — Google's apps and services. Not part of AOSP, not
redistributable, and barely fit the 1 GiB `system` here. microG is an open
re-implementation; NewPipe is a YouTube-without-Google option.

**ANR / jank / major fault / `dex2oat`** — performance terms. ANR = "Application Not
Responding." Jank = dropped/late frames. A *major fault* = the kernel had to fetch a
memory page from disk (slow; a sign of memory pressure). `dex2oat` = the on-device
app compiler that makes the first boot slow.
