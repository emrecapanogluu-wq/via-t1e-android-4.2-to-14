# 11 · Custom boot logo & animation

A small, satisfying finish: replacing the stock "Casper VIA" splash with a custom
logo and boot animation — **without** touching anything signed.

## The constraint

The stock logo lives in a `splashscreen` region that carries the **same 480-byte
signature block** as the signed `boot` image. A modified image there won't verify.

> **Do not write the modified logo to the signed splash region.** That path is signed
> and will fail (and writing signed regions is exactly what this whole project avoids).

## The safe approach

Draw the logo from a launcher inside **`system`** instead — no partition is added or
modified:

1. **`boot-logo/t1e_splash.c`** → a tiny program that paints the framebuffer black,
   blits the logo centred, and exits after ~3 seconds. If anything fails it does
   **not** block boot.
2. **`boot-logo/make_logo_rgb.py`** → converts a source image into the raw RGB blob
   the splash program expects (sized to match the panel / animation frame).
3. **`boot-logo/make_bootanimation.py`** → builds a standard Android
   `bootanimation.zip` (the animated version shown once Android is up).

Wire-up (as a *separate* change, only after boot and flicker are stable):

- Place the splash binary (`0755`) and the RGB blob under `/system/a14/` in the
  persistent system image.
- In the kexec launcher (`src/t1e_trampoline.c`), after the Volume-Up / charge checks
  and **before** `kexec -l`, `fork`+`exec`+`waitpid` the splash:
  `/system/a14/t1e_splash /system/a14/<logo>.rgb /dev/graphics/fb0`
- The launcher sets brightness to 0 before `kexec -l`; if you want the logo visible,
  move that line to just before `kexec -e`.

## Tested / not tested

- **Tested:** drawing to a 1920×1200 blob, and graceful no-ops when the logo file or
  the framebuffer device is missing.
- **Not verified on the real panel:** whether the image survives the kexec hand-off
  intact. Treat the logo as cosmetic and last-in-line — never let it get in the way
  of a clean boot.

> The branded logo asset used in the original project is **not** included in this
> repository. Use `make_logo_rgb.py` with your own artwork.

Next: [12 · Porting to another device](12-porting-to-another-device.md).
