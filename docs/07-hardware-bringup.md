# 07 · Hardware bring-up

Once Android 14 reached the home screen, each piece of hardware had to be made to
actually work. These are the real bugs, in roughly the order they were chased, with
the evidence that nailed each cause. Many are classic "old driver meets new Android"
problems.

## Display flicker (screen "coming and going" ~2 Hz)

The most visible early problem. Two independent causes:

**Backlight PWM vs. the vibrator.** The new kernel pulled in a vibrator driver
(`mid_vibra`, `CONFIG_INPUT_INTEL_MID_VIBRA`) that the stock kernel never had, and it
wrote the PMIC's clock/brightness registers (`0x61/0x62/0x67`), overwriting the
backlight PWM divider. Disabling that driver removed one flicker source.

**DSI timing mismatch.** A binary-level comparison of the stock (3.4.34) and new
(3.10.107) kernels (see [`CHANGELOG`](../CHANGELOG.md) and the register tables)
found three display-timing differences:

| Register | Stock | New kernel |
|---|---|---|
| `HTOTAL/HBLANK` (`0x60000/4`) | `0x0e50077f` | `0x081f077f` |
| DSI vertical counts (`0xb038/3c/40`) | `2 / 0x10 / 0x11` | `1 / 0xc / 0xc` |
| FIFO watermarks (`0x70030..50`) | large-panel branch | wrong branch for 1200 rows |

The new `mdfld_dsi_dpi_timing_calculation` scaled the *vertical* counts by
`bpp/(8·lanes)` where the stock didn't, and `mdfld_adjust_display_fifo` used a
≥1080-row threshold where stock used ≥1280 — so a 1200-row panel took the wrong
branch. Forcing the stock values back resolved the timing.

## eMMC drops out on every screen-on (error -110)

**Symptom:** every time the screen turned on, `mmcblk0: error -110 ... aborting`
followed by `mmc_blk_reset`.
**Cause:** turning on the panel power rail (GPIO 86) browned out the eMMC — almost
certainly an inrush-current dip. Proven by toggling *only* GPIO 86 with the screen
off and reproducing the error 20/20 times; eliminated eMMC runtime-PM, S0ix and the
regulator mode as causes first.
**Fix:** `keep_vdd=1` in the panel driver, so the rail isn't cut when the screen is
off. Test: 0/12 errors with the fix, 12/12 without. (Cost: screen-off power draw is
higher — this is one suspect for the standby drain; see [09](09-test-results.md).)

## Touch dies after sleep

**Symptom:** touch stopped working after the first sleep/wake and never recovered.
**Cause:** on `mem` suspend the kernel entered the old `earlysuspend` path, which cut
the touch IRQ with nothing to turn it back on; and the ft5x0x `late_resume` had its
reset commented out.
**Fix:** route `mem` straight to `pm_suspend` instead of `earlysuspend`, and restore
the reset + 350 ms wait + release-stuck-fingers in `ft5x0x_late_resume`.

## No deep sleep (S3)

**Symptom:** the tablet never entered true suspend; the suspend service spun on
`wakeup_count` (thousands of attempts, zero sleeps).
**Causes & fixes:** the UART-off path lacked a DMA-pointer check; and the Bluetooth
`host_wake` line, held high, was refusing suspend (`LPM_SLEEP_MODE=FALSE`). After the
kernel fixes, real S3 works **with Bluetooth on** — in a 14-minute test the device
spent ~97.5 % of screen-off time asleep.

## Audio (silent output)

Two reasons it was silent: a mixer path (`SPK/ESL-ASP Mono Volume`) was at 0 and had
to be set to the stock value (50); and the **external speaker amplifier** on GPIO 114
had to be driven (the stock `ctp_amp` logic). Owner confirmed audio works after both.

## Wi-Fi / Bluetooth

Same `bcmdhd` driver as the base project, with the T1E's own firmware/nvram
(`fw_bcmdhd_4330.bin`, `bcmdhd_4330.cal`, `bcm4330.hcd`) from the stock `/system`.
Bluetooth needed the Broadcom `libbt-vendor` rebuilt (the ASUS one forced "2
stopbit"), and the BT power pin (GPIO 110) had to be added to `bcm_bt_lpm` *before*
disabling the leftover ASUS audio-chip driver that had been holding it high by
accident. BT survived repeated on/off cycles without crashing.

## Memory pressure crashed the browser — vmalloc

**Symptom:** the browser crashed; `vmalloc` was full (binder alone used ~120 MB of
the 172 MB default).
**Fix:** raise the kernel's vmalloc reservation to ≥400 MB.

## Camera

The `ov5645`/`ov2675` kernel sensor drivers are in the port and the HAL stream +
JPEG capture work. Two app-level races were fixed (a Camera2 filmstrip adapter that
deleted the just-taken photo on the next shot, and a null buffer-pointer crash in the
camera service). The camera HAL is optional and can be left off in a first release.

## Charging

Charge current, voltage and the temperature table match stock; the only deliberate
change is a more cautious 55 °C hard cutoff (stock 60 °C). Note: on a PC USB port the
device stays in `USB100` mode (low current) — this is stock behaviour, not a bug.

## Thermal

The ASUS thermal daemon was removed; there is **no software thermal throttling** in
this ROM yet, only the hardware protection. Until a T1E thermal policy is added,
avoid long gaming/video sessions while charging and watch the temperature. A kernel
thermal watchdog that drops the clock at 60 °C is present.

Next: [08 · Performance tuning](08-performance-tuning.md).
