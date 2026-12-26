# 02 · Hardware & partitions

Everything the port has to account for, in one place.

## System-on-chip

- **Intel Atom Z2580 "Clover Trail+"** — x86, 32-bit (i686), 2 physical cores / 4
  threads via Hyper-Threading, up to **2.0 GHz**.
- **GPU: PowerVR SGX544MP2.** Driven on Android 14 by the real Imagination DDK 1.12
  (`PVRSRVKM` kernel module + `libPVR` + `gralloc.redhookbay`) inherited from the base
  project — **not** a software renderer.
- **RAM: 2 GB.** Memory pressure is a real constraint on Android 14; see
  [08 · Performance tuning](08-performance-tuning.md).
- x86 means stock Android apps run natively; ARM-only apps go through **Houdini**
  (Intel's ARM→x86 translator), also inherited from the base project.

## Peripherals

| Function | Part | Notes for the port |
|---|---|---|
| Display | `LTL089CL02`, 8.9" 1920×1200 IPS, MIPI-DSI | Panel driver `sp_ltl089cl02_vid.c`; the early flicker came from the backlight PWM clock ([07](07-hardware-bringup.md)) |
| Backlight | PMIC PWM (`PWM0CLKDIV`) | Collided with the vibrator driver — see [07](07-hardware-bringup.md) |
| Touch | FocalTech **ft5x0x** | Reset GPIO 58, IRQ GPIO 62, 10-point; late-resume reset had to be restored |
| Accelerometer | Bosch **BMA250** | Axis orientation measured on the device |
| Wi-Fi / BT | Broadcom **BCM4330** on `bcmdhd` | Firmware `fw_bcmdhd_4330.bin`, nvram `bcmdhd_4330.cal`, BT patch `bcm4330.hcd` — taken from the stock `/system`; BT power pin is GPIO 110 |
| Audio | Cirrus Logic **CS42L73** | External speaker amp on GPIO 114; mixer values from stock |
| Rear camera | OmniVision **OV5645** (5 MP) | Kernel sensor driver ported; camera HAL optional |
| Front camera | OmniVision **OV2675** | " |
| Charger | **SMB347** | Hard thermal cutoff 55 °C (stock used 60 °C) |
| Fuel gauge | **MAX17047** | Model/accuracy still being validated |
| Storage | eMMC (`mmcblk0`) | Panel power rail browned it out on every screen-on — a major bug, see [07](07-hardware-bringup.md) |

No cellular modem, no GPS verified, no compass. This is a Wi-Fi-only tablet.

## Partition table

512-byte sectors. The size that constrains everything is **`system` = 1 GiB**.

| Partition | Sectors | Size | Purpose |
|---|---:|---:|---|
| reserved | 335 872 | 164 MiB | — |
| panic | 16 384 | 8 MiB | kernel panic log |
| **factory** | 65 536 | 32 MiB | **MAC addresses + calibration — back this up, never redistribute** |
| spare | 262 144 | 128 MiB | — |
| **config** | 262 144 | 128 MiB | **per-device config — back this up** |
| cache | 1 572 864 | 768 MiB | |
| logs | 524 288 | 256 MiB | |
| **system** | 2 097 152 | **1 GiB** | the ROM must fit here |
| data | rest | ~11.9 GB | user data |

A LineageOS 21 system image compresses (squashfs) to ~820 MiB and fits the 1 GiB
`system` partition, so **no repartitioning is needed**. There is very little room
left for Google apps — this drives the GApps decision in
[08](08-performance-tuning.md) / [09](09-test-results.md).

## Boot format (OSIP, not standard Android boot)

The boot/recovery images are **OSIP**, Intel's format, not the AOSP boot image
format:

- A 512-byte `$OS$` header, an OSII entry, then the image starting at LBA 1.
- Load address `0x01100000`, entry `0x01101000`.
- The base project's `mkbootimg-wrap` and base boot image pack this correctly and
  were reused unchanged.

Stock kernel command line (abbreviated — serials removed):

```
init=/init pci=noearly console=ttyS0 console=logk0 earlyprintk=nologger loglevel=4
hsu_dma=7 kmemleak=off androidboot.bootmedia=sdcard androidboot.hardware=redhookbay
androidboot.spid=... androidboot.serialno=... ip=50.0.0.2:50.0.0.1::... vmalloc=172M
```

> The `vmalloc=172M` default turned out to be too small for Android 14's binder
> usage and caused browser crashes — raised to ≥400 MB in the kernel. See
> [07](07-hardware-bringup.md).

Next: [03 · Backup & recovery](03-backup-and-recovery.md).
