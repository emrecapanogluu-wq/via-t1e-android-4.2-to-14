# Release binaries

Built binaries are **not committed to git** (size + redistribution). They are staged
locally under `dist/` (git-ignored) and attached to a GitHub
[Release](../../releases) after the repo is pushed.

## Artifacts in `dist/`

| File | What it is |
|---|---|
| `bzImage-t1e` | The custom Linux 3.10.107 kernel with the T1E drivers (latest iteration, incl. the sleep/touch/memory fixes). Used by `kexec` and inside the recovery/boot images. |
| `recovery-t1e.img` | OSIP recovery image built **with our kernel** (so the panel/touch light up). The kexec entry point. |
| `boot-t1e.img` | OSIP boot image (our kernel). **Not flashed to the signed `boot` partition** — the bootloader enforces signing; this is for the kexec path / reference. |
| `SHA256SUMS` | Checksums for the three images. |

> Not published: the full ROM `.zip` and `system` images (redistribution + size),
> stock firmware (copyrighted), Google apps (Google's), and any per-device data.
> Build the ROM yourself from [`kernel/`](kernel/) + [`device/`](device/) per
> [docs/04](docs/04-building-android-14.md).

## Creating the GitHub release (after pushing the repo)

```sh
gh release create v1.0 \
  dist/bzImage-t1e dist/recovery-t1e.img dist/boot-t1e.img dist/SHA256SUMS \
  --title "Casper VIA T1E · Android 14 · v1.0" \
  --notes "Custom kernel + recovery/boot images. See README and docs/. Flashing can brick a device; read docs/03 and docs/05 first."
```

## ⚠️ Before flashing anything

Read [docs/03 (backup & recovery)](docs/03-backup-and-recovery.md) and
[docs/05 (root & bootloader)](docs/05-root-and-bootloader.md). Never flash another
device's IFWI/DnX/bootloader. These images are for the Casper VIA T1E / Ramos i9
(`redhookbay`) only.
