# Scripts

The install / test / benchmark scripts used throughout the project — the actual
process, warts and all. There are 49 of them.

> **Read before running.** These were written for this exact tablet and a build tree
> that is **not** shipped in this repository (they reference `build/normalN.sqfs`,
> `build/newN/`, kernel images, bind-mounts, etc.). The device serial and personal
> paths have been scrubbed and replaced with placeholders. Treat them as **worked
> examples and documentation of method**, not a ready-to-run CLI. Comments are in
> English; a few script names are Turkish (`kur`=install, `uyku`=sleep, `yuk`=load,
> `pil`=battery, `hiz`/`olc`=speed/measure, `kiyas`=benchmark, `acilis`=startup,
> `kam`=camera, `foto`=photo, `tur`=run).

## Install / boot

| Script | Purpose |
|---|---|
| `kur.sh` | Install image N from running Android, kexec it, wait for `boot_completed`. |
| `kur-k.sh`, `kurk.sh` | Install only a new kernel under image N and boot it. |
| `kurbekle.sh` | Wait for the store installs to finish; report every change. |
| `deploy-kernel.sh` | From recovery, install the kernel and arm a one-shot Android boot. |
| `trial.sh` | Install, boot once, stream logs until boot completes or dies. |
| `one-test.sh`, `update-sqfs.sh`, `update-sqfs2.sh`, `check-gz.sh`, `check-android.sh` | Lower-level image/boot helpers used during bring-up. |

## Capture / watch (robust against USB drops & reboots)

| Script | Purpose |
|---|---|
| `kayit.sh`, `kayit2.sh` | Continuous log capture that survives reboots and USB drops. |
| `watch-boot.sh`, `collect.sh`, `izle.sh` | Boot watchers / crash deduplication from a logcat stream. |

## Performance & UI benchmarks

| Script | Purpose |
|---|---|
| `kiyas.sh` | Fixed benchmark set, identical scenarios per image. |
| `acilis.sh`, `soguk.sh` | Cold-start times (+ major faults / disk reads). |
| `hiz.sh`, `uitest.sh`, `egit.sh` | Animation frame times; drawer/shade/recents gesture loops. |
| `coklu.sh` | Open several apps, switch between them; launch times, survivors, memory. |
| `ab.sh`, `ab-sched.sh`, `coz-ab.sh`, `turbo-ab.sh`, `tur25.sh`, `olc.sh`, `prof.sh` | A/B comparisons: scheduling, render resolution, GPU turbo; labelled speed runs. |
| `hwui-dene.sh` | Try a `libhwui` build live via bind-mount (undone by reboot). |

## Memory / load

| Script | Purpose |
|---|---|
| `yuk.sh`, `yuk1.sh` | Sustained mixed load, run on the tablet so a USB drop can't stop it. |
| `bellek-dev.sh` | Alternate kernel reclaim settings, 3 min each. |

## Sleep / battery

| Script | Purpose |
|---|---|
| `uyku.sh`, `uyku-al.sh` | Suspend test on the tablet after unplug; pull the logs. |
| `pil.sh`, `pil-al.sh` | Passive battery log while unplugged (charge, suspend count, touch IRQs). |
| `waketest.sh` | Screen off/on cycles — the one that crashed SurfaceFlinger in image 11. |

## Camera

| Script | Purpose |
|---|---|
| `kamfoto.sh`, `fotosay.sh` | Take photos, count survivors (the filmstrip-delete race). |
| `kamhiz.sh`, `kamyuk.sh` | Open/leave the camera quickly, under CPU contention; count HAL deaths/ANRs. |

## Feature / regression

| Script | Purpose |
|---|---|
| `tamtest.sh` | Automated feature test over ADB (`stab`/`ui`/`media`/`net`), PASS/FAIL per line. |
| `kontrol21.sh`–`kontrol23.sh`, `netd-test.sh`, `art-evidence.sh` | Targeted checks for specific fixes. |

## A recurring lesson baked into these

Several scripts exist specifically because of traps we hit: always `adb root` after a
reboot before reading `dmesg` (or you get a false "0 errors"); always use **absolute**
paths with `screencap` (a relative path makes MediaProvider scan `/`); and run long
tests **on the tablet** so a USB drop can't silently end them. See
[docs/10](../docs/10-ai-workflow.md).
