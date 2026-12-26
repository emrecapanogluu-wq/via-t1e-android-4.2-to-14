# 09 · Test results

Status as of the last session (late December 2026). "Verified" means observed
on the real tablet, not inferred from a log. The whole project, breaks included, took
about **42 hours** across several sessions.

## Working and verified

- **Boots to Android 14** and reaches the home screen; reboot comes straight back to
  Android. The fall-back to recovery after a failed boot is untested.
- **Hardware graphics** — real PowerVR SGX544 driver (not software rendering).
- **Hardware H.264 decode** — `OMX.Intel.VideoDecoder.AVC`; 720p verified bit-exact,
  ~210 fps decode vs ~32 fps in software. Local 1080p playback: 234 frames, 0 dropped.
- **Display** — stable after the backlight fix; rotation works.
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

## Partial / needs more testing

- **Cameras** — kernel drivers present, HAL stream + JPEG work, two app races fixed;
  but the camera HAL may be shipped **off** in a first release. Treat as experimental.
- **Fuel gauge (MAX17047)** — battery **percentage** accuracy not yet validated
  (model tuning open).
- **Standby battery drain** — real S3 works but draws ~193 mA (~2.9 %/h); higher than
  it should be. Prime suspect: the `keep_vdd` eMMC fix. Not yet isolated.
- **Microphone / headset** — not fully verified on-device.
- **Network policy / eBPF** — this port does not provide eBPF; traffic accounting,
  data-quota and network-policy features need separate testing.
- **Thermals** — a script lowers the CPU clock at the stock limits, but the critical
  shutdown is only logged. Avoid long load while charging.

## Open / not done

- **GPS / compass / modem** — none (Wi-Fi-only tablet; GPS not wired up).
- **Standby drain** reduction (see above).
- **First-minutes sluggishness** after boot — many processes start and compile at
  once.
- **YouTube with rotation** — occasional 2–7 s stalls when rotating during playback.
- **GApps in 1 GiB** — a full GApps package doesn't fit alongside the slim system
  (~180 MiB free). microG + a store, or NewPipe for video, are the practical routes.
  Google's apps are not redistributed here.

## What to expect

Browsing, video and light apps are usable at 1280×800. Heavy app switching and the first
minutes after a boot are slow.

Next: [10 · AI-assisted workflow](10-ai-workflow.md).
