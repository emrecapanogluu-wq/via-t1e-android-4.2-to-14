# Kernel port (Linux 3.10.107)

The T1E's device-specific drivers ported into the base project's LineageOS 21 kernel.
This is a **derivative work of the Linux kernel and is licensed GPL-2.0.**

## Contents

```
patches/0001-t1e-kernel-initial.patch   first pass, superseded by the next file: panel LTL089CL02, touch ft5x0x, sensor bma250
patches/t1e-kernel-all.patch.gz          full driver port (adds smb347 charger, max17047 gauge,
                                          cs42l73 audio, BCM4330 Wi-Fi/BT, ov5645/ov2675 cameras)
patches/t1e-kernel-final.patch           kexec, charger, Wi-Fi, display and touch fixes
patches/t1e-kernel-late.patch            all later edits, up to the published build #24
history/                                  the same later edits, step by step (#10 to #24)
config/config-24                          full configuration of the published kernel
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
   patch -d kernel/asus/T00F -p1 < patches/t1e-kernel-late.patch
   ```
3. Use `config/config-24` as `.config`. It is the exact configuration of the published kernel.
4. Build with the GCC 4.9 cross/host toolchain (see `build/kb.sh` for the exact
   invocation; adjust the toolchain path to your machine).

Output is a `bzImage` (~6.3 MB). It is published on the [Releases](../../releases)
page, not committed here.

## Is the published kernel really this source?

Yes. On 27 Dec 2026 we built the base project plus the three patches again, from a clean
copy, and compared the result with build #24 before its host name was edited. The unpacked
kernel is 14,361,888 bytes and 44 of them differ:

- the build time inside the Wi-Fi driver, twice,
- three file dates in the built-in start-up archive,
- the build ID, which is computed from the rest.

`System.map` and `.config` are identical.

## How it got there (#10 to #24)

[`history/`](history/) keeps the scripts that made the later edits, one per build. You do not
need them: `t1e-kernel-late.patch` holds the result. Their paths belong to the old build host.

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
