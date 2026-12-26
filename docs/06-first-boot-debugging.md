# 06 · First-boot debugging

A ROM that compiles is not a ROM that boots. Android 14's `init`, ART runtime and
graphics stack each made their own demands on a 2013 kernel. These are the failures
that stood between "installed" and "home screen", and how each was found — mostly by
reading `logcat`/`dmesg` from the device over `adb` and following the last thing that
happened before the hang.

## 1 · ART runtime couldn't start — `memfd_create`

**Symptom:** `system_server` died repeatedly inside ART's JIT.
**Cause:** ART's `libartbase` used `memfd_create` in a way the 3.10 kernel's backport
didn't satisfy; `TARGET_HAS_MEMFD_BACKPORT` was false and the fallback path was wrong.
**Fix:** patched `libartbase/base/memfd.cc` and rebuilt the ART APEX (re-signed with
the matching certificate). After this, boot passed the point where it had been dying.

## 2 · SurfaceFlinger crashing on graphics buffers

**Symptom:** repeated SurfaceFlinger crashes, including on every screen sleep/wake.
**Causes & fixes (several related bugs in the SGX path):**

- SurfaceFlinger started a *second* graphics allocator inside itself, so buffer IDs
  collided ("Duplicate ID"). Fixed with
  `ro.surface_flinger.start_graphics_allocator_service=false`.
- `GLESRenderEngine` deleted a cached `EGLImage` without removing it from
  `sCachedFbos`, so the driver later read freed memory. Fixed in the engine.
- `GLFramebuffer::setNativeWindowBuffer` freed an uncached `EGLImage` before its
  texture was allocated. Fixed.

## 3 · Everything paused one second at a time — HIDL

**Symptom:** boot crawled; hundreds of one-second stalls.
**Cause:** every HIDL `getService` call slept 1 second (observed 458 times in one
boot). It was also behind a ~500 ms Bluetooth start-up crash.
**Fix:** removed the sleep in `libhidlbase`.

## 4 · Networking stalled `system_server` for 68 seconds — netd / eBPF

**Symptom:** `system_server` blocked 68 s in `NetdService.get`; the BPF loader
finished with status 1 and `ro.kernel.ebpf.supported=false`.
**Cause:** LineageOS's `NetdUpdatable` treated the eBPF property as always-true.
**Fix:** a narrow patch (`platform/patches/packages-modules-Connectivity.patch`) that skips the eBPF init path *only*
when the property is explicitly false, preserving the Android default otherwise.
(This port does not provide eBPF; traffic accounting and network policy therefore
need separate testing.)

## 5 · The hardware watchdog reset mid-boot

**Symptom:** the device reset ~58 s into the first boot.
**Cause:** `watchdogd` wasn't started until `odrefresh` finished compiling, but
`odrefresh` took longer than the watchdog timeout.
**Fix:** start `watchdogd` from `on init`.

## Smaller first-boot fixes

- **`ueventd`**: the stock `ueventd.redhookbay.rc` was being ignored; device nodes
  (including `/dev/pvr_sync` for the GPU) were missing. Resolved by using
  `system/vendor/etc/ueventd.rc`.
- **EGL selection**: `persist.graphics.egl` / `ro.hardware.egl` had to be pointed at
  the PowerVR driver explicitly.
- **FM radio**: a forced preload of a missing `libfmjni.so` aborted a boot stage;
  the mandatory preload entry was removed (no FM hardware anyway).
- **Apps couldn't write to `Android/data`**: an empty `mmcblk0p5` was mounting over
  `/config` and hiding `configfs` (`/config/sdcardfs`); the stray fstab line was
  removed.

## The method, not just the fixes

Every one of these was found the same way: install, boot, and **capture the device's
own `logcat`/`dmesg` up to the exact moment it hung** — then fix the last thing that
happened, not the first thing that looked suspicious. A recurring trap was declaring
success from a USB re-enumeration or a "0 errors" log that was really an *old* log;
after any reboot, `adb root` must succeed first or `dmesg` comes back empty and tests
report a false "0 errors". See [10 · AI workflow](10-ai-workflow.md) for how that
discipline was (and wasn't) kept.

Next: [07 · Hardware bring-up](07-hardware-bringup.md).
