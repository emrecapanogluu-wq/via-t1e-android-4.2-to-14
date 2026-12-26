# First-run checklist

A printable, do-it-in-order checklist for the first install on the tablet. Start only
once you have root (the root step is the device owner's — see
[05 · Root & the bootloader](05-root-and-bootloader.md)).

## 0 · Prep
- [ ] Battery at least 70 %, a good USB cable
- [ ] ROM built from source, checksums recorded ([04 · Building](04-building-android-14.md))
- [ ] Stock images and the restore scripts ready ([03 · Backup & recovery](03-backup-and-recovery.md))
- [ ] `adb` connects to the T1E and only the T1E

## 1 · Read-only verification (nothing is written)
- [ ] Root actually works on the stock system
- [ ] The stock system still boots normally
- [ ] **`factory` and `config` partitions backed up to your computer, checksummed.**
      Wi-Fi/BT MAC and calibration live here and are *not* in the stock ROM. Do not
      continue until this backup exists.

## 2 · Temporary boot (nothing written to boot/recovery)
Boot the custom kernel from the recovery ramdisk (kexec).
- [ ] Screen shows an image; orientation and colours correct
- [ ] Touch hits the right spot
- [ ] Your computer sees the device over `adb`
- [ ] Kernel log (`dmesg`) captured to your computer
- [ ] Charge current, battery %, temperature look sane

**Stop conditions:** screen black for 60 s, tablet too hot to hold, or battery temp
over 45 °C → hold power 10–15 s to power off. Then boot normally; stock Android
should return.

## 3 · Install (wipes the tablet — confirm first)
- [ ] All of step 2 passed
- [ ] ROM updater writes only `system`; `data` and `cache` are formatted separately
- [ ] After install, the tablet boots **only** via the custom kernel (stock kernel
      can't boot this system)
- [ ] Writing the `boot` partition: only with a separate, explicit decision

**Rollback:** boot to `droidboot` and run `surgical-restore`
([03](03-backup-and-recovery.md)).

## 4 · First boot
First boot is slow (apps compile on-device). Give it ~15 minutes; capture
`adb logcat` meanwhile.
- [ ] Wi-Fi  - [ ] Bluetooth  - [ ] Speaker  - [ ] Headset  - [ ] Microphone
- [ ] Rotation  - [ ] Brightness  - [ ] Sleep/wake  - [ ] Charging  - [ ] Video playback
- Camera may be off by default — expected.
- Critical thermal shutdown is only logged: no long gaming/video while charging on the first
  tries; watch the temperature.

## Never
Write to `IFWI`, `DnX` or `droidboot`; flash another model's image.
