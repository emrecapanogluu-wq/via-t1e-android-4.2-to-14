# Build the ROM yourself

There is no ready ROM to download. The image on our tablet contains Google apps and closed
Intel/ASUS files we may not redistribute, plus the owner's debug key. This folder holds
what you need to build your own from public sources.

## What you need

- Ubuntu 22.04 on x86_64, about 300 GB of free disk, 32 GB of RAM (or RAM plus swap)
- `git`, `git-lfs`, `repo`, `rsync`, `patch`, `ccache`, `python3` and the usual
  [Android build packages](https://source.android.com/docs/setup/start/requirements)
- Do not build on macOS: its file system mixes up kernel files that differ only in case

## Steps

```sh
git clone https://github.com/emrecapanogluu-wq/via-t1e-android-4.2-to-14.git
cd via-t1e-android-4.2-to-14
sudo mkdir -p /opt/los21 && sudo chown "$USER" /opt/los21
rom/build.sh prepare     # download about 100 GB, apply every patch
rom/build.sh build       # compile; the ZIP path is printed at the end
```

`prepare` does this, in order:

1. Downloads Android with every project pinned in `manifest-pinned.xml`, so later upstream
   changes cannot break the patches.
2. Clones the [base project](https://github.com/furkngld/lineage-21.0-asus-T00F) at the
   exact commit this port was written for.
3. Applies the base project's patches, then our kernel, device and platform patches.

## What was checked

| Check | Result |
|---|---|
| All patches applied to clean sources, compared with our own source tree | Identical, apart from one speed profile we left out ([details](../platform/README.md)) |
| Published kernel rebuilt from this source | Same code; only build times, file dates and the build ID differ ([details](../kernel/README.md)) |
| Pinned versions | List accepted by `repo`; three projects downloaded as a sample, all three correct |
| `build.sh` run from start to end on an empty machine | **Not done yet** |
| ZIP made by `build.sh` started on the tablet | **Not done yet** |

Please [open an issue](https://github.com/emrecapanogluu-wq/via-t1e-android-4.2-to-14/issues)
with your result if you try it.

## The ZIP is not the last step

Our tablet runs image #30: a ZIP build unpacked, then edited in small steps. A fresh ZIP has
the source fixes but not these edits:

| Edit | Why |
|---|---|
| `image/t1e_sched.rc` → `/system/etc/init/` | More CPU share for the app on screen |
| `image/t1e_compile.sh` → `/system/etc/` | Compiles the main apps once after an update |
| `image/t1e_btaddr.sh` → `/system/etc/` | Makes a stable Bluetooth address; the tablet has none |
| `image/t1e_boot.sh`, `t1e_boot.rc` | Falls back to recovery when Android does not start |
| `image/t1e_thermal.rc`, [`t1e_thermal.sh`](../scripts/t1e_thermal.sh) | Temperature watch. It only logs; read the warning in the script |
| `ro.config.size_override=1280,800`, `ro.sf.lcd_density=160` | Largest single speed gain |
| `ro.surface_flinger.start_graphics_allocator_service=false` | Stops a graphics buffer crash |
| `ro.opengles.version=131072` | Without it Play thinks there is no OpenGL |
| `dalvik.vm.dex2oat-threads=4`, `dalvik.vm.dex2oat-cpu-set=0,1,2,3` (also the `background-` pair) | Large apps finish compiling |
| `start watchdogd` in an `on init` block | The first boot is slow; without it the hardware watchdog resets the tablet |
| `/proc/gburst/threshold_low` 10 and `threshold_high` 20 after boot | GPU goes to 533 MHz sooner |
| `swappiness 100` in `init.zram.rc` | Fewer stalls when switching apps |
| `config` line removed from `fstab.redhookbay` | It hid `/config/sdcardfs` from apps |
| Four `processor` entries in `/system/lib/arm/cpuinfo` | Unity games hung at 0 % |
| `gralloc.redhookbay.so`: debug-only `MapperSanityCheck` returns success | Compositor crash under load |

`t1e_compile.sh` and `t1e_btaddr.sh` also need a service entry in an `.rc` file; the
[engineering log](../CHANGELOG.md) and [docs/08](../docs/08-performance-tuning.md) give the background.

## Before you install

Do not flash the ZIP as you would on a phone. This tablet's bootloader rejects unsigned boot
images, so Android starts through `kexec`. Follow the
[first-run checklist](../docs/first-run-checklist.md) and back up `factory` and `config` first.
