# 04 · Building Android 14

> **Short version:** [`rom/build.sh`](../rom/README.md) downloads the sources, applies every
> patch and builds the ZIP. This page explains what it does.

The goal of this stage: produce a flashable LineageOS 21 (Android 14) image whose
kernel contains the T1E's own drivers.

## Build host, not the laptop

A full LineageOS 21 source tree is ~100 GB and the build is heavy. **Do it on a
Linux build host with real cores and disk**, not on a laptop — especially not on a
case-insensitive macOS filesystem, which silently corrupts kernel source checkouts.
(We used a cloud VM; details are deliberately omitted — any Linux box with ~8 cores,
32 GB RAM and ~200 GB free works.)

The base project also ships a **GitHub Actions** pipeline, which is a perfectly good
zero-infrastructure alternative if you don't want to run your own host.

## Three things get built

```
┌─ kernel (Linux 3.10.107) ──── base project's kernel + our T1E driver port
├─ device tree ─────────────── base project's asus-T00F tree + our T1E overlay
└─ the rest of LineageOS 21 ── synced from the LineageOS 21 manifest
         └──► assembled into boot.img / recovery.img / system image / ROM zip
```

### 1. The kernel port

We forked the base project's kernel branch and ported the T1E's device-specific
drivers into it, taken from the Ramos i9 3.10.20 kernel and verified against the
live tablet:

- Panel `LTL089CL02` (`sp_ltl089cl02_vid.c`)
- Touch `ft5x0x` (reset GPIO 58, IRQ 62)
- Accelerometer `bma250`
- Charger `smb347` + fuel gauge `max17047`
- Audio codec `cs42l73`
- Wi-Fi/BT `BCM4330` (`bcmdhd`)
- Cameras `ov5645` / `ov2675`

The port is published here as patches and a defconfig:

```
kernel/patches/0001-t1e-kernel-initial.patch   panel + touch + sensor (first pass)
kernel/patches/t1e-kernel-all.patch.gz         full driver port
kernel/patches/t1e-kernel-final.patch          kexec, charger, display and touch fixes
kernel/patches/t1e-kernel-late.patch           later edits, up to the published build #24
platform/patches/                              fixes to Android itself, in the order of `series`
kernel/config/config-24                         exact configuration of build #24
kernel/build/kb.sh                              the one-shot build helper
```

It builds cleanly with **GCC 4.9** (an old toolchain is required for this old
kernel). See [`kernel/README.md`](../kernel/README.md).

> **Milestone (proof it compiles in the real tree):** the very first thing we
> produced was a `recovery.img` (OSIP, ~14.7 MB) built with our kernel inside the
> full Android 14 tree. That proved our drivers compile and pack correctly before a
> single byte was written to the tablet.

### 2. The device-tree overlay

On top of the base `asus-T00F` device tree we layered a T1E overlay:
`device/patches/t1e-device-all.patch.gz`. It sets 1920×1200 / 240 dpi, marks the
device Wi-Fi-only, removes the modem/GPS/compass and the ASUS-specific services,
writes T1E audio and sensor HALs (the base ones target different chips), and — the
important safety choice — **the ROM's updater never writes `boot` or `recovery`**
(see [05](05-root-and-bootloader.md) for why).

### 3. Assembling the ROM

With kernel and device tree in place, `lunch` the T1E target and build. A few
real-world build snags we had to clear:

- A dangling reference to `cuttlefish` in `platform_testing/.../proxy` that the slim
  manifest excludes — neutralised the same way the base project's CI does.
- An unused-parameter error in `power.cpp`.
- The dev-only `boot-debug.img` fails to build on this target; it is not part of the
  ROM and is ignored.

The output is a LineageOS 21 ROM zip (~680 MB) plus `boot.img`, `recovery.img`,
`ramdisk.img` and the raw `kernel`. We checksummed everything, confirmed the
`system` image fits the 1 GiB partition, and confirmed the updater only writes
`system`.

> The ROM zip and system images are **not** committed here (size + redistribution).
> You build your own; the kernel and recovery images are on [Releases](../../releases).

## On Google apps

The slimmed system plus microG leaves only ~180 MiB free in the 1 GiB `system`
partition, which is not enough for a full GApps package. Options and trade-offs are
discussed in [09 · Test results](09-test-results.md). **Google's apps are not
redistributed in this project.**

Next: [05 · Root & the bootloader](05-root-and-bootloader.md).
