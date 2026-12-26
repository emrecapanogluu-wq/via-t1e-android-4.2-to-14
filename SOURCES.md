# Sources & credits

This project stands on other people's work. Everything below is public. If you are
porting a similar device, this list is your starting map.

## Base project (the fork point)

- **[furkngld/lineage-21.0-asus-T00F](https://github.com/furkngld/lineage-21.0-asus-T00F)**
  — LineageOS 21 (Android 14) for the ASUS Zenfone 5 / A500CG, the same Intel
  "Clover Trail+" SoC family. The source of the real PowerVR SGX544 driver, hardware
  H.264 decode and Houdini ARM translation on Android 14. The T1E port is built on
  top of this (kernel branch + device tree + its `mkbootimg-wrap` and OSIP base image).
- **[furkngld/lineage-18.1-asus-T00F](https://github.com/furkngld/lineage-18.1-asus-T00F)**
  — the Android 11 equivalent, useful as a cross-reference.

## Device kernel (the T1E's own drivers)

- **[alef78/x86_ramos_i9_kernel](https://github.com/alef78/x86_ramos_i9_kernel)** —
  an **unofficial** 3.10.20 kernel for the Ramos i9. Ramos never published its kernel
  source, so alef78 rebuilt the drivers, partly by reverse engineering, and made them work
  after `kexec`. Our panel (`LTL089CL02`), touch (`ft5x0x`),
  charger (`smb347`), gauge (`max17047`), audio (`cs42l73`) and sensor (`bma250`)
  drivers were ported forward from here.
- **[alef78/x86_ramos_i9_kexec_tools](https://github.com/alef78/x86_ramos_i9_kexec_tools)**
  and **[alef78/intel-ifwi-study](https://github.com/alef78/intel-ifwi-study)** —
  kexec tooling and IFWI notes for this exact device.

## Same-SoC references (redhookbay / Z2580)

- **[github.com/lenovo-k900](https://github.com/lenovo-k900)** — device/kernel trees
  and x86 recovery (CWM / TWRP / PhilZ) for the `redhookbay` board. Note: the K900 is
  a phone with a different panel/touch, so its recovery boots blind on the T1E — this
  is why we built our own recovery with our kernel.
- **[chernov11029365-netizen/-me302c-android-7.1.2](https://github.com/chernov11029365-netizen/-me302c-android-7.1.2)**
  — an Android 7.1.2 kexec port for a related tablet.

## Root / temp-recovery research (FBRL family)

Used only as reference; this project did **not** end up needing an exploit (an
unsigned `fastboot flash system` was accepted — see [docs/05](docs/05-root-and-bootloader.md)).

- thalheim's FBRL write-up (blog.thalheim.io, 2015-12-25) and the original XDA thread
  (2975096, via the Wayback Machine).
- Reference launcher internals: **[ia74/acer-iconia-cwm-launcher](https://github.com/ia74/acer-iconia-cwm-launcher)**.
- CWM/TWRP x86 work by **[github.com/vampirefo](https://github.com/vampirefo)**.

## Upstream Android

- **LineageOS 21** and **AOSP** (Android 14). The ART `memfd` fix was derived from the
  AOSP source: `android.googlesource.com/platform/art/+/refs/tags/android-14.0.0_r1/libartbase/base/memfd.cc`.

## Toolchain

- **GCC 4.9** cross/host toolchain — required to build the 3.10 kernel (newer GCCs
  miscompile it).

## Not bundled here (get them yourself)

- **Stock Casper/Ramos firmware** — copyrighted; obtain from the vendor. Used for the
  recovery net and for firmware blobs ([docs/03](docs/03-backup-and-recovery.md)).
- **Google apps (GApps/GMS)** — Google's; not redistributable. **microG** is the open
  alternative; **NewPipe** covers YouTube without Google.

## This project

Independent, non-commercial, for one end-of-life tablet. Not affiliated with Casper,
Ramos, ASUS, Intel, Imagination, Google or the LineageOS project. See
[LICENSE](LICENSE) for how the parts are licensed (MIT / GPL-2.0 / upstream).
