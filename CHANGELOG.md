# Engineering log

Dated record of the work, newest first. Condensed and translated from the session
logs. Image/kernel numbers are internal build iterations.

## 2026-12-27 — complete source

- Kernel #24 can be rebuilt from this repository: the last changes are in
  `t1e-kernel-late.patch`. A clean rebuild differs from the published kernel only in
  build times, file dates and the build ID.
- `rom/build.sh` downloads pinned sources, applies every patch and builds the ROM ZIP.
- The full set of Android patches replaces the five early ones in `platform/patches/`.

## 2026-12-26 — stability & performance (image 30, kernel #24)

- **Touch-after-sleep fixed** and **real S3 suspend works with Bluetooth on** (14-min
  test: ~97.5 % of screen-off time asleep). `mem` suspend routed straight to
  `pm_suspend`; BT `host_wake` no longer blocks suspend.
- **Big apps now compile** on-device: `dex2oat` given 4 threads (cores 0–3), and the
  CPU no longer pinned to 800 MHz while the screen is off during compile. GMS now
  compiles in 139 s and Opera in 38 s; before, both hit the 570 s limit. Cold launch: Opera 2.8 → 1.7 s, YouTube 4.8 → 3.0 s.
- **Subway Surfers 0 % hang fixed**: `houdini`'s `/system/lib/arm/cpuinfo` had no
  `processor` lines, so Unity read "Cores = 0" and spun forever. Added four lines.
- **Memory thrashing fixed**: kernel reclaim `file_first=0`, `swappiness` raised,
  `max_cached_processes 32 → 10`. App-switch test 179 → 160 s; major faults 170k → 72k.
- **eMMC `error -110` on every screen-on fixed**: panel power rail (GPIO 86) browned
  out the eMMC; `keep_vdd=1` keeps the rail up when the screen is off (0/12 errors
  with fix vs 12/12 without).
- **Compositor crash under load fixed**: a `gralloc.redhookbay` refcount bug
  ("Duplicate ID") in the debug sanity check; patched the faulty branch.
- Open: ~193 mA S3 drain (suspect `keep_vdd`), heavy first 2–3 minutes after boot,
  YouTube-with-rotation stalls, fuel-gauge accuracy, GPS.

## 2026-12-25 (evening) — graphics, apps, smoothness (images 20–29)

- **SurfaceFlinger** no longer allocates a 1×1 texture every frame; main-thread CPU
  22 % → ~11 %.
- **Resolution is the dominant cost**: jank 1920×1200 ~24 % → 1280×800 ~5 %.
- **Play Store compatibility**: `ro.opengles.version=131072`; rebuilt `services.jar`
  for GMS privileged perms; `libstagefright` crop fix; `libEGL` timestamp stub.
  YouTube, Chrome, Play Store, a Unity game all installed and ran.
- **Audio fixed** (owner-confirmed): mixer path to stock value + speaker amp on GPIO
  114. **Bluetooth** rebuilt (`libbt-vendor`), BT power pin GPIO 110 handled.
- **Hardware H.264** verified: 720p bit-exact, ~210 fps decode.

## 2026-12-25 (afternoon) — root, recovery, kexec on the real tablet

- **Root** achieved on the stock system via an unsigned `fastboot flash system` (no
  exploit needed; earlier assumption that an exploit was required was wrong).
- **Android 14 recovery boots via kexec**: screen, touch, `adb` root, charging and
  gauge work; `boot`/`recovery` never written. Panel must be in D0i3 before `kexec -e`.
- First-boot failures found and fixed: ART `memfd_create`, SurfaceFlinger buffer
  bugs, 1-second HIDL stalls, 68 s netd/eBPF stall, mid-boot watchdog reset,
  `ueventd`/EGL/FM/`configfs` issues. Several `fastboot flash system` iterations.
- Custom **boot animation** produced; splash tooling written.
- Stock-vs-new kernel comparison produced the display register tables. The flicker itself
  came from the backlight PWM divider (`0x62`: 8 → 1).

## 2026-12-24/25 — build the ROM

- **Device confirmed as Ramos i9** (brand strings, image names, IFWI match).
- **Stock ROM downloaded + verified** (MD5), all images extracted and integrity-checked.
- Full `/system` backed up; `factory`/`config` partitions backed up.
- **Recovery net** written (`surgical-restore`, IFWI excluded).
- **Kernel port** into LineageOS 21 kernel (3.10.107): panel, touch, sensor, then
  charger, gauge, audio, Wi-Fi/BT, cameras. Audio + accelerometer HALs written.
- Linux build host set up; ~100 GB source synced; patches applied; `lunch` OK.
- **First successful build (proof):** a `recovery.img` (OSIP, 14.7 MB) with our
  kernel — our drivers compile and pack in the real Android 14 tree.
- On-device life test: `fastboot boot` is **stubbed** ("boot command stubbed on this
  platform!"); tablet returned safely to stock, nothing written.
- **Full Android 14 ROM built** (~680 MB) and checksummed; updater writes only
  `system`, never `boot`/`recovery`.

---

Total effort across sessions: ~42 hours.
