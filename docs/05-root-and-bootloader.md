# 05 · Root & the bootloader

This is the step that makes or breaks the project, and the one that is most
device-specific. Read the warnings.

> **Scope.** This page documents *what happened on this specific tablet* so the
> history is complete and reproducible by its owner. It is **not** an exploit kit and
> does not contain a secure-boot bypass. For a different device, the equivalent step
> is yours to perform with the published community tooling for *that* device. If a
> device's bootloader cannot be worked with safely, the honest answer is that the
> project stops there.

## The obstacle

The T1E ships a **locked, signed bootloader** (`droidboot` 0.5, Intel's userspace
fastboot). Two consequences:

1. It expects **signed** boot images. An unsigned kernel in the `boot` partition
   will not start — so we must **never rely on writing `boot`**, and the ROM's
   updater is built to leave `boot`/`recovery` untouched.
2. `fastboot boot` (RAM-boot an image without flashing) is **stubbed** on this
   platform. We confirmed this on-device: it replies *"boot command stubbed on this
   platform!"* and writes nothing. So the usual "just boot it to test" shortcut is
   not available here.

## What actually worked (the honest history)

Earlier research assumed a bootloader exploit would be required. On this tablet it
turned out **simpler**: `droidboot` accepted an **unsigned `fastboot flash system`**.
Because `system` is not signature-enforced the way `boot` is, flashing a stock-based
`system` image that includes a `setuid` `su` binary yields **root on the otherwise
stock Android 4.2.2** — with no exploit, using the vendor's own fastboot path.

From there, the custom Android 14 kernel runs via **`kexec`**:

- A recovery ramdisk boots and, from it, `kexec` loads and jumps into **our** kernel
  (which carries the T1E's display/touch drivers — the ramdisk does not).
- `boot`, `recovery`, `droidboot` and IFWI are **never written.** Root persistence and
  the Android 14 install live in `system`, which is reversible from the stock backup.
- One detail that matters: the panel must be put into its low-power **D0i3** state
  before `kexec -e`, or the hand-off corrupts the display.

The small programs that implement this hand-off are in [`src/`](../src/):

| File | Role |
|---|---|
| `su.c` | the minimal `setuid` helper that establishes root on stock |
| `t1e_init.c` | early init shim for the kexec path |
| `t1e_trampoline.c` | prepares the console/command line and performs `kexec -l` / `-e` into our kernel |
| `t1e_postboot.c` | post-boot bring-up (display sync, PVR service, tuning) |
| `vdc_dump.c` | read-only display-controller register dump, used throughout debugging |

> **Why not SuperSU or Magisk?** SuperSU is an opaque blob we chose to avoid. Magisk
> installs by patching the **boot** ramdisk — which violates "never touch `boot`" and
> the signed-boot enforcement — so it is not viable here. A recovery-based `kexec`
> keeps every change inside `system`.

## Making it permanent

For a permanent install the tablet must reach our kernel on **every** boot, from a
bootloader that only trusts its signed stock boot image. The approach used here is a
small launcher in `system` that, after a healthy boot, arms the *next* boot to go to
Android 14, and falls back to recovery if a boot fails. Verified transitions:
recovery → Android, and a normal `adb reboot` → Android.

## The recovery image

No prebuilt recovery matched the T1E's panel and touch (community recoveries for
this SoC are for *phones* with different displays — they boot blind). So the recovery
image was **built with our own kernel**, because it is the kernel's drivers, not the
ramdisk, that light up the screen and touch. That image is on [Releases](../../releases).

## If anything goes wrong

Boot to `droidboot` and run `surgical-restore` (see
[03](03-backup-and-recovery.md)). The worst case observed in research for this
method is a *recoverable* soft-brick, not a hard IFWI brick — precisely because the
method stays out of `boot`/`recovery`/`droidboot`/IFWI.

Next: [06 · First-boot debugging](06-first-boot-debugging.md).
