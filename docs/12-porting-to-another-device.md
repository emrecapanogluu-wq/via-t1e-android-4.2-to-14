# 12 · Porting to another device — a playbook

Want to do this for *your* old tablet? This is the generic process, distilled from
the T1E project. It won't be push-button — every device differs — but the shape of
the work is the same, and following the order below avoids most of the pain.

> **First, a reality check.** Not every device is feasible. If its bootloader can't
> be worked with safely, or no project exists for its SoC, the honest outcome may be
> "this one can't be done." That's a valid result, not a failure of effort.

## Phase 0 — Decide if it's worth it

- Is the device a **spare** whose data you can lose? If not, stop, or get a second
  unit to experiment on.
- Can you find **any** custom-Android project for its **SoC family** (not necessarily
  the exact model)? That existing work is what makes the project possible. If there's
  nothing, it's a research expedition, not a port.

## Phase 1 — Identify the device (don't skip this)

Cheap tablets are rebrands. Find the real reference design:

```sh
adb shell getprop | grep -Ei 'product|model|hardware|board|platform'
# search the stock /system for brand strings:
adb shell su -c "grep -rsil 'ramos\|lenovo\|asus\|<suspected brand>' /system/lib /system/*.prop"
# note the bootloader / firmware version strings too
```

The reference-design name (for the T1E, `redhookbay`) is your search key. See
[01](01-device-identification.md).

## Phase 2 — Build the recovery net *before* anything else

- Obtain and verify the **stock firmware** (so you can go back).
- Back up the **whole `/system`**.
- Back up the **`factory`/`config`-style partitions** that hold MAC addresses and
  calibration — these are **not** in the stock ROM. Keep them off-device and private.
- Write and dry-run a **restore** path to the bootloader.
- **Never flash another device's low-level firmware** (IFWI/DnX/aboot/bootloader).

Full detail: [03](03-backup-and-recovery.md). **Do not proceed until you can roll
back.**

## Phase 3 — Pick a base and build

- Fork the **closest project on the same SoC** (for us: a Zenfone 5 LineageOS 21
  tree). It carries the hardest parts — the GPU driver, video decode, app
  translation.
- Build on a **Linux host or CI**, not a laptop; never on a case-insensitive
  filesystem.
- Port your device's **own drivers** (panel, touch, sensors, Wi-Fi, audio, charger,
  cameras) from the stock kernel source into the base project's kernel.
- Overlay a **device tree** for your resolution, radios present/absent, and HALs.
- **Milestone:** build a `recovery.img` with your kernel *before* writing anything —
  it proves your drivers compile and pack.

Detail: [04](04-building-android-14.md).

## Phase 4 — Root & run your kernel (the device-specific wall)

This is the part that varies most by device, and the part that is **yours** to do
with the published tooling for *your* device:

- Learn how your bootloader behaves: is it locked? does it enforce signed `boot`? is
  `fastboot boot` available? (On the T1E: locked, signed-boot enforced, `fastboot
  boot` stubbed.)
- Find the **least invasive** route to running code — on the T1E it was an unsigned
  `fastboot flash system` for root, then **kexec** from a recovery to run the custom
  kernel, never touching `boot`/`recovery`/firmware. Your device may differ.
- Prefer methods that stay **reversible** (inside `system`) over flashing signed
  partitions.

Detail and the honest boundaries: [05](05-root-and-bootloader.md).

## Phase 5 — Make it boot, one failure at a time

Expect several first-boot failures (ART runtime, SurfaceFlinger, HIDL, netd, the
watchdog were ours). The method that works:

1. Install, boot, and **capture the device's own `logcat`/`dmesg` up to the hang.**
2. Fix the **last** thing that happened, not the first suspicious-looking line.
3. After every reboot, make sure `adb root` succeeds **before** reading logs, or
   you'll get empty logs and false "0 errors."
4. Change **one thing per flash.**

Our five fixes: [06](06-first-boot-debugging.md).

## Phase 6 — Bring up the hardware

Go peripheral by peripheral, with evidence for each cause. Watch for the classics:
display timing/flicker, power-rail brownouts, touch-after-sleep, suspend blockers,
audio amp GPIOs, vmalloc size. Detail: [07](07-hardware-bringup.md).

## Phase 7 — Tune for the hardware you have

The biggest lever is usually **render resolution**; then **memory** (reclaim rules,
cached-process cap); then compositor allocations and `dex2oat` threads. Measure every
change and **drop the ones that don't help** instead of shipping them on faith.
Detail: [08](08-performance-tuning.md).

## Doing it with an AI assistant and keeping it reliable

An AI assistant can do most of the hands-on work, but only if you hold the line on
discipline (we learned this the hard way — [10](10-ai-workflow.md)):

- **Brief it with the real device facts** (Phase 1 output) and point it at a status
  file, not a wall of re-explanation.
- **Separate roles:** let one context build/reason host-side, another drive the
  physical device. Keep risky on-device actions in one place.
- **Demand a captured device log for every "it works."** No log, no claim.
- **One variable per test; confirm each irreversible write separately.**
- **Keep a dated engineering log** (newest first) so the next session — human or AI —
  resumes from facts, not memory. See [`CHANGELOG.md`](../CHANGELOG.md).

## The one rule that never bends

> Back up `factory`/`config`. Keep a tested rollback. Never write another device's
> IFWI/DnX/bootloader. Everything else is recoverable; that is not.

See the [Glossary](glossary.md) for any term above you're unsure about.
