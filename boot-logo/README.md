# Boot logo & animation tools

Tools to replace the stock splash with your own — **without touching the signed boot
image**. Full explanation: [docs/11](../docs/11-boot-logo.md).

| File | What it does |
|---|---|
| `t1e_splash.c` | Tiny C program: paints the framebuffer black, blits an RGB logo centred, exits after ~3 s. Never blocks boot on error. Run from `system` on the kexec path. |
| `make_logo_rgb.py` | Convert a source image into the raw RGB blob `t1e_splash` expects (sized to the panel / animation frame). |
| `make_bootanimation.py` | Build a standard Android `bootanimation.zip`. |

## Use

```sh
python3 make_logo_rgb.py your-logo.png logo.rgb      # produce the blob from YOUR artwork
cc -O2 -o t1e_splash t1e_splash.c                     # build the splash (cross-compile for the device)
python3 make_bootanimation.py ...                     # optional animated version
```

Then wire `t1e_splash` into the kexec launcher as described in
[docs/11](../docs/11-boot-logo.md).

> The branded logo asset from the original project is **not** included. Bring your
> own artwork.
