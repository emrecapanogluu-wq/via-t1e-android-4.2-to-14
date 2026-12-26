# 12 · Porting to another device

**English** · [Türkçe](12-porting-to-another-device.tr.md)

How to do this on a different tablet or phone, old or new. The order of the steps stays
the same. What changes is how you start your own system, and which existing project you
build on.

> **Use a spare device.** A wrong write can brick it, and unlocking erases it.

## The route

```mermaid
flowchart TD
  A["1 · Identify the device"] --> B("Is there already a ROM<br/>for this exact model?")
  B -->|"yes"| C["Install that one.<br/>You do not need a port"]
  B -->|"no"| D("Can the bootloader<br/>be unlocked?")
  D -->|"yes"| E("Treble device,<br/>Android 9 or newer?")
  E -->|"yes"| F["Route A<br/>try a GSI"]
  E -->|"no"| G["Route B<br/>port from a similar device"]
  D -->|"no"| H("Is there a published method<br/>for this exact model?")
  H -->|"yes"| G
  H -->|"no"| I["Stop.<br/>Use another device"]
```

| Route | What it is | Effort |
|---|---|---|
| **Existing ROM** | LineageOS or a community build for your exact model | Lowest |
| **A: GSI** | A generic system image. Your phone keeps its own kernel and vendor drivers | Low to medium |
| **B: Port** | A project for the same chip, plus your device's own drivers. This is what the T1E needed | High |

## Step 1: Identify the device

Everything else depends on these answers. Nothing here changes the device:

```sh
adb shell getprop ro.product.model
adb shell getprop ro.board.platform             # chip family: your main search term
adb shell getprop ro.build.version.release      # Android version now
adb shell getprop ro.product.first_api_level    # version it launched with (may be empty)
adb shell getprop ro.product.cpu.abilist        # 32-bit, 64-bit or x86
adb shell uname -r                              # kernel version
adb shell getprop ro.treble.enabled             # true = Treble
adb shell getprop ro.boot.slot_suffix           # _a or _b = A/B slots
adb shell getprop ro.boot.dynamic_partitions    # true = "super" partition
```

The T1E's close relatives are listed in [Related devices](related-devices.md).

Cheap tablets are often rebrands, so also search the stock `/system` for other brand
names. That is how the T1E turned out to be a Ramos i9 ([01](01-device-identification.md)).

**Done when** you know the chip, the kernel version, the launch version and the real model.

## Step 2: Prepare the way back

1. Get the stock firmware for your **exact** model and check its checksum.
2. Back up the partitions that are unique to your unit: calibration, MAC addresses and,
   on phones, the modem data that holds the IMEI. The stock firmware does not contain them.
3. Find out how to reach the flashing mode with the buttons only.
4. Write down the restore commands.

**Done when** you could restore the device even if Android no longer starts. See
[03](03-backup-and-recovery.md).

## Step 3: Check the bootloader

- **It can be unlocked:** follow the maker's own procedure. On devices with standard
  fastboot it is `fastboot flashing unlock`. It erases user data.
- **It is locked for good:** look for a published method for your exact model. Without one,
  stop here. A method for another model can brick yours.

The T1E was a special case: it rejects unsigned `boot` images but accepted an unsigned
`system`, so our kernel starts through `kexec` ([05](05-root-and-bootloader.md)). Do not
expect that on other devices.

## Step 4: Route A, try a GSI

For devices with Treble that run Android 9 or newer and have an unlocked bootloader.

1. Pick the image that matches your CPU (`arm64`, `arm` or `x86_64`).
2. Follow the current [GSI instructions](https://source.android.com/docs/core/tests/vts/gsi)
   and your maker's flashing notes.
3. Test calls, camera, sound, fingerprint and sleep before you rely on it.

**Done when** the home screen appears. If a few parts fail, fix those. If it does not boot,
go to Route B.

## Step 5: Route B, port from a similar device

1. **Find a base:** a working project for the **same chip**, with the Android version you want.
2. **Build it unchanged** on a Linux machine. This proves that your build setup works.
3. **Add your device:** screen, touch, storage and charger first, then Wi-Fi and sound,
   cameras last. The drivers come from your maker's kernel source.
4. **Try it without a permanent write** if the device allows it, for example with
   `fastboot boot`.
5. **Install, read the log, fix the last failure, repeat.** Change one thing at a time.

**Done when** the home screen appears and survives a reboot. See
[04](04-building-android-14.md), [06](06-first-boot-debugging.md) and
[07](07-hardware-bringup.md).

## What changes with the age of the device

Look up the version the device **launched** with. An update does not always add the newer
layout.

| Launched with | What is different | What it means for you |
|---|---|---|
| **4.x to 7** | No Treble. Drivers and system are mixed together. Old 3.x or 4.x kernel | Route B only. Expect kernel backports, as on the T1E |
| **8 to 9** | Treble: vendor drivers are separate from the system | A GSI is possible from Android 9 |
| **10 to 11** | `system` and `vendor` live inside one `super` partition | Flash them from `fastbootd`, not from the bootloader |
| **12** | Generic kernel (GKI) on devices with kernel 5.10 or newer | Device drivers are kernel modules. Keep the maker's `vendor_boot` |
| **13 and newer** | The generic ramdisk moved to `init_boot` | Root tools patch `init_boot`, not `boot` |

## What changes with the Android version you want

The kernel is usually the limit:

| Target | Kernel to expect |
|---|---|
| **Android 14** (LineageOS 21) | Our 3.10 kernel works, but only with [platform patches](../platform/) and without eBPF, so per-app data limits are not available |
| **Android 15** (LineageOS 22) | LineageOS 22.2 still supported many devices on 4.4 and 4.9 |
| **Android 16** (LineageOS 23) | Needs 5.4, or an older kernel with the eBPF features added. In late 2025 that work existed down to 4.14 |

A lower target is often the better choice. With 2 GB of RAM or less, an older Android
version leaves more memory for apps.

## Phone or tablet?

| Phones add | Why it matters |
|---|---|
| Modem, SIM, calls, VoLTE | Often the hardest part. Check emergency calls before daily use |
| IMEI and modem calibration | Back them up first and never copy them from another phone |
| Fingerprint, NFC, several cameras | They depend on the maker's closed drivers |
| Banking apps | Many refuse to run on an unlocked or rooted device |

Tools differ by brand too. Many devices use `fastboot`, while Samsung uses its own Download
mode. Unlocking rules differ by brand, model and country.

## Working with an AI assistant

Start with the facts from Step 1. You can paste this:

```text
I want to install a newer Android version on this device. It is a spare; its data can be lost.

Model / real model:
Chip (ro.board.platform):
Android now / launched with:
Kernel (uname -r):
Treble / A-B slots / dynamic partitions:
Bootloader: locked / unlocked / unknown
Stock firmware available: yes / no
Backups made:

Rules:
1. First search for an existing ROM for this exact model, then for the same chip.
2. Show me the source for every file and command you suggest.
3. Do not write to the device before I confirm that exact command.
4. Never use a bootloader or firmware file from another model.
5. Change one thing per test, and show the device log before you say it works.
```

Keep a dated log of what was tried ([our changelog](../CHANGELOG.md) is an example). The
mistakes we made with AI tools are in [10](10-ai-workflow.md).

## When to stop

- The bootloader is locked and no method exists for your exact model.
- You cannot get the stock firmware.
- There is no kernel source and no project for the same chip.

## Rules that apply to every device

1. Never write a bootloader or low-level firmware file from another model.
2. Never relock the bootloader while a modified system is installed.
3. Do not flash an older bootloader. Rollback protection can stop the device from starting.
4. Do not flash a patched boot image that someone else made, even for the same model.

## Sources

[GSI](https://source.android.com/docs/core/tests/vts/gsi) ·
[Dynamic partitions](https://source.android.com/docs/core/ota/dynamic_partitions/implement) ·
[Generic boot partition](https://source.android.com/docs/core/architecture/partitions/generic-boot) ·
[Device state](https://source.android.com/docs/security/features/verifiedboot/device-state) ·
[Magisk installation](https://topjohnwu.github.io/Magisk/install.html) ·
[LineageOS 23 announcement, community copy](https://community.e.foundation/t/lineage-23-primetime-release/76174)

Unknown word? See the [Glossary](glossary.md).
