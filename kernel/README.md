# Kernel port (Linux 3.10.107)

The T1E's device-specific drivers ported into the base project's LineageOS 21 kernel.
This is a **derivative work of the Linux kernel and is licensed GPL-2.0.**

## Contents

```
patches/0001-t1e-kernel-initial.patch   first pass, superseded by the next file: panel LTL089CL02, touch ft5x0x, sensor bma250
patches/t1e-kernel-all.patch.gz          full driver port (adds smb347 charger, max17047 gauge,
                                          cs42l73 audio, BCM4330 Wi-Fi/BT, ov5645/ov2675 cameras)
patches/t1e-kernel-final.patch           kexec, charger, Wi-Fi, display and touch fixes
late-changes/                             edits made after that, kernels #10 to #24
config/t1e_defconfig                      defconfig: KEXEC + the drivers above
config/t1e_defconfig-v2                   iteration with later tweaks
build/kb.sh                               one-shot build helper
```

## Building

This old kernel needs an **old toolchain — GCC 4.9** (newer GCCs miscompile it).

1. Clone the base project's kernel repo (ASUS `asus-T00F` kernel, LineageOS 21
   branch). **Clone on Linux**, never on a case-insensitive macOS filesystem.
2. Apply the patches in order:
   ```sh
   zcat patches/t1e-kernel-all.patch.gz | git apply
   git apply patches/t1e-kernel-final.patch
   ```
3. Use `config/t1e_defconfig` as `.config`.
4. Build with the GCC 4.9 cross/host toolchain (see `build/kb.sh` for the exact
   invocation; adjust the toolchain path to your machine).

Output is a `bzImage` (~6.3 MB). It is published on the [Releases](../../releases)
page, not committed here.

## Later changes (#10 to #24)

The published `bzImage-t1e` is build #24. The edits between the patches above and that
build are in [`late-changes/`](late-changes/), as the scripts that made them. Run on the
build host in number order, they edit the source tree and then build it. The paths in them
belong to that host, so treat them as a record.

| Build | Change |
|---|---|
| 10–11 | Panel supply value, backlight PWM divider (flicker), touch reset on resume. `kernel11-cumulative.patch` holds the tree state here |
| 12 | ION system heap for software codecs |
| 14 | `splice` from Unix sockets |
| 15 | Camera (`patches/kernel-cam.patch`) |
| 16 | Speaker amplifier on GPIO 114 |
| 17 | `vmalloc` raised to 400 MB |
| 18 | Headset, battery status, ION log, Bluetooth power (`patches/01`–`04`) |
| 19 | Audit off by default, plus four display and graphics patches |
| 20 | `keep_vdd` (eMMC errors) |
| 21 | `file_first` and the higher `swappiness` limit |
| 22–24 | Suspend and Bluetooth wake (`kernel22-24.patch`) |

> **Missing:** the four patch files that `kernel19.sh` applies (`01-vsync-irq-timestamp`,
> `02-highpri-display-workqueues`, `03-pvr-page-pool`, `04-atom-usercopy-kconfig`) are not
> in this repository yet, so build #24 cannot be reproduced exactly from it.

## Key device-specific points

- Panel `sp_ltl089cl02_vid.c`: 1920×1200; `keep_vdd=1` keeps the rail up when the
  screen is off (fixes the eMMC brownout — see [docs/07](../docs/07-hardware-bringup.md)).
- Touch `ft5x0x`: reset GPIO 58, IRQ 62; `late_resume` restores reset + 350 ms wait.
- `mem` suspend routed to `pm_suspend` (not the old `earlysuspend`).
- `vmalloc` raised to ≥400 MB.
- The vibrator driver (`CONFIG_INPUT_INTEL_MID_VIBRA`) is **off** — it fought the
  backlight PWM.
- BT power pin GPIO 110 added to `bcm_bt_lpm`; the stray ASUS audio driver
  (`CONFIG_A1026`) that held it high is off.
