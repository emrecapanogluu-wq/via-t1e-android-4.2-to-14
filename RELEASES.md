# Release binaries

Built binaries are **not committed to git** (size + redistribution). They are staged
locally under `dist/` (git-ignored) and attached to a GitHub
[Release](../../releases) after the repo is pushed.

## Artifacts in `dist/`

| File | What it is |
|---|---|
| `bzImage-t1e` | The custom Linux 3.10.107 kernel with the T1E drivers (build #24, 26 Dec 2026). This is the kernel the test results refer to; `kexec` starts it. |
| `recovery-t1e.img` | **Not tested on the tablet.** Early OSIP recovery image with kernel build #4 (25 Dec), without the later fixes. For reference only. |
| `boot-t1e.img` | **Not tested on the tablet; do not flash.** Early OSIP boot image with kernel build #4. The bootloader rejects unsigned boot images. |
| `SHA256SUMS` | Checksums for the three images. |

> On 27 Dec 2026 the build host name in `bzImage-t1e` and `recovery-t1e.img` was replaced
> with a placeholder. Only those letters and the checksums or padding around them changed;
> no code did. The edited kernel file itself has not been started on the tablet yet.

> Not published: the full ROM `.zip` and `system` images (redistribution + size),
> stock firmware (copyrighted), Google apps (Google's), and any per-device data.
> Build the ROM yourself from [`kernel/`](kernel/) + [`device/`](device/) per
> [docs/04](docs/04-building-android-14.md).

## Creating the GitHub release (after pushing the repo)

```sh
gh release create v1.0 \
  dist/bzImage-t1e dist/recovery-t1e.img dist/boot-t1e.img dist/SHA256SUMS \
  --title "VIA T1E (Ramos i9) · Android 4.2.2 → 14 · v1.0" \
  --notes "Custom kernel + recovery/boot images. See README and docs/. Flashing can brick a device; read docs/03 and docs/05 first."
```

## Before flashing anything

Read [docs/03 (backup & recovery)](docs/03-backup-and-recovery.md) and
[docs/05 (root & bootloader)](docs/05-root-and-bootloader.md). Never flash another
device's IFWI/DnX/bootloader. These images are for the Casper VIA T1E / Ramos i9
(`redhookbay`) only.
