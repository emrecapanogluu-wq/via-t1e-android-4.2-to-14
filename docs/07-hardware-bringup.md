# 07 · Hardware bring-up

Once Android 14 reached the home screen, each piece of hardware had to be made to
actually work. These are the real bugs, in roughly the order they were chased, with
the evidence that nailed each cause. Many are classic "old driver meets new Android"
problems.

## Display flicker (about twice a second)

**Cause:** the backlight PWM clock. The PMIC divider `PWM0CLKDIV` (register `0x62`) was 8.
In a numbered on-device test the flicker stopped with the divider at 1, and also at 100 %
brightness, where the PWM does not switch.
**Fix:** the panel driver writes 1. Stock Android runs with 8 and does not flicker; the
reason for that difference is still unknown.

Two other differences from the stock kernel were found on the way. Neither was shown to
cause the flicker:

- The new kernel enabled a vibrator driver (`CONFIG_INPUT_INTEL_MID_VIBRA`) that writes
  the same PMIC registers.
- Some display-controller values differ:

| Register | Stock | New kernel, before changes |
|---|---|---|
| `HTOTAL/HBLANK` (`0x60000/4`) | `0x0e50077f` | `0x081f077f` |
| DSI vertical counts (`0xb038/3c/40`) | `2 / 0x10 / 0x11` | `1 / 0xc / 0xc` |
| FIFO watermarks (`0x70030..50`) | large-panel branch | wrong branch for 1200 rows |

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

The ASUS thermal daemon was removed. [`t1e_thermal.sh`](../scripts/t1e_thermal.sh)
replaces it and uses the limits from the stock configuration: it lowers the CPU to
1333 MHz when the `skin1` sensor reaches 60 °C or the CPU reaches 95 °C, and to 800 MHz
when `skin1` reaches 74 °C. The critical shutdown only writes a log line in this trial
build, so watch the temperature under long load.

Next: [08 · Performance tuning](08-performance-tuning.md).
