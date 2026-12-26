# Device-tree overlay

`patches/t1e-device-all.patch.gz` is the T1E overlay applied on top of the base
project's `device/asus/T00F` tree (ASUS Zenfone 5, LineageOS 21). It derives from
that upstream tree and keeps its upstream license.

## What the overlay does

- Display **1920×1200 / 240 dpi**; marks the device **Wi-Fi-only**.
- Removes modem, GPS, compass and the ASUS-specific services.
- Adds T1E **audio HAL** and **accelerometer HAL** (the base HALs target different
  chips): mixer values from the stock settings, accelerometer axes measured on the
  device. If the hardware doesn't come up, these fail safe instead of blocking the
  system.
- **The ROM updater never writes `boot` or `recovery`** (`releasetools.py`): on a
  locked, signed bootloader an unsigned `boot` would make the tablet unbootable. See
  [docs/05](../docs/05-root-and-bootloader.md).
- First-boot debugging aids: SELinux permissive and `adb` enabled over USB. Tighten
  these for a daily-use build.

## Applying

```sh
# from the root of the source tree; rom/build.sh does this for you
zcat /path/to/t1e-device-all.patch.gz | git apply
patch -d device/asus/T00F -p1 < /path/to/t1e-device-late.patch
```

Reuses the base project's `mkbootimg/mkbootimg-wrap` and base boot image for OSIP
packing unchanged (the boot command line and OSIP format match the T1E's).
