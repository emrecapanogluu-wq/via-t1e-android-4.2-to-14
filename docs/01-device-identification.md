# 01 · Identifying the device

The single most useful thing we did was figure out **what the tablet really is**.

A "Casper VIA T1E" returns almost nothing useful in a search — it is a small
Turkish-market brand. But cheap 2013 tablets were rarely designed by the company
whose name is on the box; they were **rebrands** of a reference design. If you can
name the original, you inherit everyone else's work on it.

## The evidence

The T1E is a rebrand of the **Ramos i9** (the "CA" firmware variant). Confirmed by:

- The tablet's own `/system/lib/hw/bluetooth.default.so` contains the string
  **"Ramos i9"**.
- Stock system files are named `wallpaper_i9_*`, and the stock ROM's image files are
  named **`RAMOSI9CA-*`**.
- The stock IFWI version (`sys.ifwi.version`) reads **`F9.DB`**, matching the Ramos i9.
- The kernel command line reports `androidboot.hardware=redhookbay` — the Intel
  reference board name for this SoC.

> **How to do this on any device:** `grep` the stock `/system` for brand strings,
> read the stock ROM's internal file names, and note `ro.product.*`,
> `androidboot.hardware` and the IFWI/bootloader version strings. One of them usually
> names the reference design.

## Why it matters

Knowing it is a Ramos i9 / `redhookbay` board told us:

1. **Which SoC family it belongs to** — Intel Atom Z2580 "Clover Trail+", the same
   chip family as several ASUS and Lenovo devices that *do* have community Android
   ports.
2. **Which base project to fork.** We chose
   [`furkngld/lineage-21.0-asus-T00F`](https://github.com/furkngld/lineage-21.0-asus-T00F)
   (ASUS Zenfone 5 / A500CG). It already drives the real PowerVR SGX544 on Android 14,
   does hardware H.264 decode, and runs ARM apps through Houdini — the three hardest
   problems for this chip, solved upstream.
3. **Which sources exist for our exact kernel.** The Ramos i9 kernel source
   (`alef78/x86_ramos_i9_kernel`, unofficial) gave us the T1E's own panel, touch, charger and
   sensor drivers to port forward.

## The deltas we had to port

The base project is a *phone*. Starting from it, the T1E differs in:

| Area | Base (Zenfone 5, T00F) | T1E |
|---|---|---|
| Panel | 720×1280 | **1920×1200** `LTL089CL02` |
| Touch | Synaptics | **FocalTech ft5x0x** (reset GPIO 58, IRQ 62) |
| Wi-Fi/BT | BCM43362 | **BCM4330** (same `bcmdhd` driver, our own firmware/nvram) |
| Modem | present | **none** (Wi-Fi-only tablet; disabled) |
| Cameras | — | **OV5645 / OV2675** |
| Charger / gauge | — | **SMB347 / MAX17047** |
| Sensor | — | **BMA250** accelerometer |

The boot command line (`androidboot.hardware=redhookbay`) and the OSIP boot packing
format are **identical** to the base project's, which is why its `mkbootimg` wrapper
and base boot image could be reused unchanged.

> A board sharing the SoC is **not** the same board. Firmware that is specific to
> the chip or to another device's board — `IFWI`, `DnX`, bootloader — must never be
> flashed from one device onto another. See [03 · Backup & recovery](03-backup-and-recovery.md).

Next: [02 · Hardware & partitions](02-hardware-specs.md).
