# 05 · Root & the bootloader

This is the step that makes or breaks the project, and the one that is most
device-specific. Read the warnings.

> **Scope.** This page documents *what happened on this specific tablet* so the
> history is complete and reproducible by its owner. It is **not** an exploit kit and
> does not contain a secure-boot bypass. For a different device, the equivalent step
> is yours to perform with the published community tooling for *that* device. If a
> device's bootloader cannot be worked with safely, the answer is that the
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

## What actually worked

Earlier research assumed a bootloader exploit would be required. On this tablet it
turned out **simpler**: `droidboot` accepted an **unsigned `fastboot flash system`**.
Because `system` is not signature-enforced the way `boot` is, flashing a stock-based
`system` image that includes a `setuid` `su` binary yields **root on the otherwise
stock Android 4.2.2** — with no exploit, using the vendor's own fastboot path.

From there, the custom Android 14 kernel runs via **`kexec`**:

- The signed stock kernel boots first. A launcher in `system` then uses `kexec` to jump
  into **our** kernel, with either the Android 14 or the recovery ramdisk.
- `boot`, `recovery`, `droidboot` and IFWI are **never written.** Root and the
  Android 14 install live in `system`, which can be restored from the stock image.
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
> the signed-boot enforcement — so it is not viable here. A `kexec` launcher
> keeps every change inside `system`.

## Making it permanent

The bootloader only trusts its signed stock boot image, so every start goes through the
stock kernel first:

```mermaid
flowchart TD
  A["Power on"] --> B["droidboot<br/>checks the signature"]
  B --> C["Signed stock kernel 3.4.34"]
  C --> D{"Launcher in system"}
  D -->|"Volume Up, charger mode<br/>or missing files"| E["Stay on stock"]
  D -->|"Volume Down"| H["kexec: our kernel<br/>+ LineageOS recovery"]
  D -->|"otherwise"| G["kexec: our kernel<br/>+ Android 14"]
```

Two transitions were checked on the tablet: recovery to Android, and a normal
`adb reboot` back to Android. The fall-back to recovery after a **failed** boot has not
been tested.

## The recovery image

No prebuilt recovery matched the T1E's panel and touch, so recovery uses our own kernel
plus a recovery ramdisk, both started by `kexec`. The `recovery-t1e.img` on the Releases
page is an earlier build that was never started on the tablet; see
[RELEASES.md](../RELEASES.md).

## If anything goes wrong

Boot to `droidboot` and run `surgical-restore` (see
[03](03-backup-and-recovery.md)). The worst case observed in research for this
method is a *recoverable* soft-brick, not a hard IFWI brick — precisely because the
method stays out of `boot`/`recovery`/`droidboot`/IFWI.

Next: [06 · First-boot debugging](06-first-boot-debugging.md).
