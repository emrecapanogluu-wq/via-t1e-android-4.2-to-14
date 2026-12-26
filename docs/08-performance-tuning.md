# 08 · Performance tuning

Android 14 on a 2013 dual-core with 2 GB RAM is never going to be a flagship. But a
lot of the initial sluggishness was fixable, and most of it came down to two things:
**too many pixels** and **memory pressure**. All figures below were measured on the
tablet; the benchmark scripts are in [`scripts/`](../scripts/).

## The biggest lever: resolution

The dominant cost was simply the panel's **1920×1200** = ~2.3 M pixels for a
SGX544MP2 to composite every frame. Measured janky-frame rate while scrolling:

| Render resolution | Home screen jank | Panel jank |
|---|---:|---:|
| 1920×1200 (native) | ~23–24 % | ~25–26 % |
| 1600×1000 | ~13–14 % | ~11 % |
| **1280×800** | **~4–6 %** | ~6–7 % |

![Janky frames by render resolution](../.github/assets/chart-jank.svg)

Dropping the *render* resolution to **1280×800** (`wm size` / `wm density`) cut jank
from ~24 % to ~5 % — the single most effective change. The GPU only offers 400/533
MHz and raising the memory clock lives in IFWI (untouchable), so pixels were the
knob that mattered.

## Memory: stop thrashing

With 2 GB and no swap headroom, app-switching thrashed the disk. The kernel's old
reclaim rule (`file_first=1`) was throwing away file pages and forcing constant major
faults (kswapd at 25–33 %). Changes:

- Kernel `mm/vmscan.c`: `file_first=0`, raise the `swappiness` ceiling.
- `vm.swappiness=100`, `file_first=0`.
- Cap background apps: `activity_manager max_cached_processes 32 → 10`.

Effect of the background-app cap on the app-switch test (one comparison, 3 rounds each): time **179 → 160 s**, major faults **170k → 72k**,
swap-ins **94k → 28k**, kswapd CPU **55 → 27 s**, ANRs **1 → 0**.

## SurfaceFlinger & compositor

- `cleanupPostRender` was allocating a 1×1 texture **every frame** (tearing down and
  rebuilding a render target on the SGX). Made it allocate only when needed:
  SurfaceFlinger main-thread CPU **22 % → ~11 %**.
- A `gralloc.redhookbay` refcount bug ("Duplicate ID" in the debug sanity check) was
  crashing the compositor under load; patched the faulty branch to not NULL-read.

## Boot & app-launch time

- First boot is slow because apps compile on-device (`dex2oat`). Giving `dex2oat` 4
  threads (cores 0–3) instead of 1, and not pinning the CPU to 800 MHz while the
  screen is off during compile, let both compiles finish: GMS in **139 s** and
  Opera in **38 s**. Before that they hit the 570 s limit and never completed.
- Cold-launch after tuning: **Opera 2.8 → 1.7 s**, **YouTube 4.8 → 3.0 s** (median of
  3 runs).

![Cold launch before and after tuning](../.github/assets/chart-launch.svg)

## CPU / GPU governor

`power.cpp` had pinned the CPU at 1.6 GHz; raised to `cpuinfo_max_freq` (2.0 GHz).
The gain was small and thermals stayed at 51/57 °C. `SCHED_FIFO` for SurfaceFlinger,
a 1000 Hz kernel tick, a PGO'd `libhwui`, and GPU burst tuning were all tried and
gave little or nothing. Each was **measured and dropped**; none shipped on a guess.

## App compatibility (so the Play Store would cooperate)

- `ro.opengles.version=131072` — without it the Play Store marked every app
  "incompatible".
- Rebuilt `services.jar` so a `/data` update of Google Mobile Services could be
  granted privileged permissions; the matching `.prof` so `system_server` would
  compile.
- `libstagefright` crop fix (resolution changes showed a green band) and a `libEGL`
  `get_frame_timestamps` stub (Unity games called into a null).
- `houdini`'s `/system/lib/arm/cpuinfo` had no `processor` lines, so a Unity game
  (Subway Surfers) read "Cores = 0" and spun forever at 0 %. Adding four lines fixed
  it.

## Honesty about limits

- The UI is usable but not "daily-driver smooth" at native resolution; 1280×800 is
  the sweet spot.
- Standby still draws more than it should (~193 mA in S3), with `keep_vdd` the prime
  suspect (the eMMC fix in [07](07-hardware-bringup.md) has a power cost).
- The first 2–3 minutes after boot are heavy while everything starts and compiles.

See [09 · Test results](09-test-results.md) for the full verified/open list.
