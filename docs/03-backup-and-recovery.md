# 03 · Backup & the recovery net

Do this **before** you write anything to the device. On a locked-bootloader Intel
tablet the difference between "annoying setback" and "dead brick" is almost entirely
whether you prepared a way back.

## The golden rule

> **Never flash another model's `IFWI`, `DnX`, `SoftFuse` or `droidboot`.**

These are the low-level firmware. They are specific to this exact board. Flashing a
different device's low-level firmware (e.g. an ASUS Zenfone 5 unlock tool, or a
Flipkart XT901 "update" that rewrites IFWI) is the one mistake with no recovery.
Everything else on this project was recoverable; this is not. Our restore scripts
**exclude IFWI/DnX by design.**

## What to back up

1. **The stock firmware**, so you can return to Android 4.2.2. For the T1E this is the
   vendor's `Casper Via T1E.zip` (verify its MD5 against the vendor's page). It
   contains Intel's Phone Flash Tool, `flash.xml`, `partition.tbl`, and all the stock
   partition images (boot, droidboot, recovery, logo, `system.img.gz`, plus
   IFWI/DnX/SoftFuse). We extracted and integrity-checked every image. **This file is
   copyrighted — obtain it from the vendor, do not redistribute it.**

2. **A full copy of the running `/system`**, as a fallback source of drivers,
   firmware blobs and mixer/config files. (On the T1E this was ~698 MB.)

3. **The `factory` and `config` partitions** — this is the step people skip and
   regret. They hold the **Wi-Fi/BT MAC addresses and radio/display calibration**,
   and these are *not* in the stock ROM. If you wipe them without a copy, your
   adapters fall back to a default MAC and calibration is gone. Pull them to your
   computer and verify the checksums. **Never publish these — they are per-device
   secrets.**

```sh
# with root on the stock system, one partition at a time, e.g.:
adb shell su -c 'dd if=/dev/block/by-name/factory of=/sdcard/factory.img'
adb pull /sdcard/factory.img
# repeat for config; then sha256sum both and keep them off-device
```

## The recovery net

[`scripts/surgical-restore.sh`](../scripts/surgical-restore.sh) writes the stock
`system`, `boot` and `recovery` images back over `fastboot`. It leaves the partition
table, `factory`, `config`, `data`, `droidboot` and IFWI alone. You supply the stock
images:

```sh
adb reboot bootloader
scripts/surgical-restore.sh /path/to/extracted-stock-images
```

> **The vendor's full restore erases `factory` and `config`.** The sequence in the stock
> `flash.xml` rewrites the partition table and erases `factory`, `system`, `cache`,
> `config`, `logs`, `spare` and `data`, and it also rewrites `droidboot`. The stock ROM
> has no copy of your `factory` and `config` data. Treat that route as a last resort, and
> only with your own backups of both partitions. It is not scripted here for that reason.

## Confirm your rollback works *first*

Before the first risky write, prove you can get back:

1. Device boots to `droidboot` and your computer sees it in `fastboot devices`.
2. The three stock images are extracted and match their checksums.
3. The stock system still boots normally.

Only then move on to [04 · Building Android 14](04-building-android-14.md).
