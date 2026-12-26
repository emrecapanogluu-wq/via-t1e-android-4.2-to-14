# 09 · Test results

Honest status as of the last session (late December 2026). "Verified" means observed
on the real tablet, not inferred from a log. The whole project, breaks included, took
about **42 hours** across several sessions.

## ✅ Working and verified

- **Boots to Android 14** and reaches the home screen; reboot comes straight back to
  Android (recovery is the fallback).
- **Hardware graphics** — real PowerVR SGX544 driver (not software rendering).
- **Hardware H.264 decode** — `OMX.Intel.VideoDecoder.AVC`; 720p verified bit-exact,
  ~210 fps decode vs ~32 fps in software. Local 1080p playback: 234 frames, 0 dropped.
- **Display** — stable after the timing/flicker fixes; rotation works.
- **Touch** — accurate, and now survives sleep/wake.
- **Sleep / wake** — real S3 deep sleep works, with Bluetooth on (~97.5 % of
  screen-off time asleep in a 14-min test).
- **Audio** — speaker output works (owner-confirmed).
- **Wi-Fi** and **Bluetooth** — connect; BT survives repeated on/off cycles.
- **Charging** — current/voltage/temperature sane.
- **ARM app translation** (Houdini) — ARM-only apps run.
- **Play Store** — recognises the device; installs apps (YouTube, Chrome, Play Store
  self-update, a Unity game all installed and ran).
- **Brightness, keyboard, standard rotation** — work.

## ⚠️ Partial / needs more testing

- **Cameras** — kernel drivers present, HAL stream + JPEG work, two app races fixed;
  but the camera HAL may be shipped **off** in a first release. Treat as experimental.
- **Fuel gauge (MAX17047)** — battery **percentage** accuracy not yet validated
  (model tuning open).
- **Standby battery drain** — real S3 works but draws ~193 mA (~2.9 %/h); higher than
  it should be. Prime suspect: the `keep_vdd` eMMC fix. Not yet isolated.
- **Microphone / headset** — not fully verified on-device.
- **Network policy / eBPF** — this port does not provide eBPF; traffic accounting,
  data-quota and network-policy features need separate testing.
- **Thermals** — only hardware protection + a kernel clock-drop watchdog; **no
  software thermal daemon**. Avoid long load while charging until one is added.

## ❌ Open / not done

- **GPS / compass / modem** — none (Wi-Fi-only tablet; GPS not wired up).
- **Standby drain** reduction (see above).
- **First-minutes sluggishness** after boot — many processes start and compile at
  once.
- **YouTube with rotation** — occasional 2–7 s stalls when rotating during playback.
- **GApps in 1 GiB** — a full GApps package doesn't fit alongside the slim system
  (~180 MiB free). microG + a store, or NewPipe for video, are the practical routes.
  Google's apps are not redistributed here.

## Reality check on expectations

This is the newest independently-verified Android on this exact chip; the previous
high-water mark for the SGX544 family was Android 7.1 (2019). Expect a tablet that is
**usable for browsing, video and light apps at 1280×800**, not a smooth modern
flagship. That it runs Android 14 with hardware graphics and video at all is the
achievement.

Next: [10 · AI-assisted workflow](10-ai-workflow.md).
