<p align="center">
  <img src=".github/assets/banner.png" alt="VIA T1E (Ramos i9) — Android 4.2.2 upgraded to Android 14 (LineageOS 21)" width="100%">
</p>

# VIA T1E (Ramos i9) · Android 4.2.2 → Android 14 (LineageOS 21)

<p align="center">
  <strong>English</strong> &nbsp;·&nbsp; <a href="README.tr.md">Türkçe</a>
</p>

<p align="center">
  <img alt="Android 14" src="https://img.shields.io/badge/Android-14%20(LineageOS%2021)-3DDC84">
  <img alt="From Android 4.2.2" src="https://img.shields.io/badge/from-4.2.2%20(2013)-9e9e9e">
  <img alt="Platform" src="https://img.shields.io/badge/platform-Intel%20Atom%20Z2580%20%C2%B7%20x86-0071C5">
  <img alt="GPU" src="https://img.shields.io/badge/GPU-PowerVR%20SGX544-5A2D81">
  <img alt="Status" src="https://img.shields.io/badge/status-boots%20%26%20usable-3DDC84">
  <img alt="License" src="https://img.shields.io/badge/license-MIT%20%2F%20GPL--2.0-orange">
</p>

<p align="center">
  <a href="#the-device">Device</a> &nbsp;·&nbsp;
  <a href="#at-a-glance">Status</a> &nbsp;·&nbsp;
  <a href="#documentation">Docs</a> &nbsp;·&nbsp;
  <a href="docs/12-porting-to-another-device.md">Port your own</a> &nbsp;·&nbsp;
  <a href="FAQ.md">FAQ</a> &nbsp;·&nbsp;
  <a href="../../releases">Downloads</a>
</p>

Bringing **Android 14** to the **Casper VIA T1E** — an 8.9", Intel Atom
"Clover Trail+" tablet that shipped in 2013 with Android 4.2.2 and never
received another update.

No Android 14 build exists for this tablet by name. This repository documents,
stage by stage, how one was **built from source, ported, flashed, debugged and
tuned** until the device became usable for daily tasks again — and how someone
could repeat the process for a similar device.

> **Result:** Android 14 builds, installs and boots on the T1E with hardware
> accelerated graphics (real PowerVR SGX544 driver, not a software renderer),
> hardware H.264 video decode, and ARM-app translation. Speaker audio, Wi-Fi, Bluetooth,
> touch, sleep/wake, charging, rotation and the Play Store all work. See
> [Test results](docs/09-test-results.md) for what is verified and what is still open.

## Start here

| You want to | Read |
|---|---|
| Do this on **another tablet or phone** | [Porting guide](docs/12-porting-to-another-device.md): a decision chart, then five steps |
| Do this on a **T1E or Ramos i9** | [Backup](docs/03-backup-and-recovery.md) → [Build](rom/README.md) → [Root and bootloader](docs/05-root-and-bootloader.md) → [First-run checklist](docs/first-run-checklist.md) |
| Check **your own model** | [Related devices](docs/related-devices.md): Ramos i9, Flipkart XT901, Acer A1-830, Zenfone 5 |
| See **what works** | [Test results](docs/09-test-results.md) |
| Look up a **word** | [Glossary](docs/glossary.md) |

There is no ready-to-install ROM file here: it would contain Google and Intel/ASUS files we may not
redistribute. [`rom/build.sh`](rom/README.md) downloads the public sources, applies every patch and builds one.

## Screenshots

Captured on the tablet itself. The interface language is Turkish.

| Home screen | Settings |
|---|---|
| ![Android 14 home screen on the T1E](.github/assets/screens/home.png) | ![Settings, with the device listed as VIA T1E](.github/assets/screens/settings.png) |
| **First-run setup** | **Keyboard** |
| ![LineageOS welcome screen](.github/assets/screens/setup.png) | ![On-screen keyboard](.github/assets/screens/keyboard.png) |

---

## At a glance

| ✓ Working | ◐ Partial | ✗ Open / none |
|---|---|---|
| Boots to Android 14 | Cameras (experimental) | Standby drain (~193 mA) |
| Graphics — real SGX544 (HW) | Fuel-gauge accuracy | First-minutes lag after boot |
| H.264 video decode (HW) | Microphone / headset | YouTube stalls on rotation |
| Audio · Wi-Fi · Bluetooth | Network policy / eBPF | GApps in a 1 GiB `system` |
| Touch · sleep/wake · charging | — | GPS / compass / modem (none) |
| Play Store · ARM apps (Houdini) | — | — |

Detail and evidence: [Test results](docs/09-test-results.md).

---

## The device

| | |
|---|---|
| **Marketed as** | Casper VIA T1E (Turkey) |
| **Actually** | Rebrand of **Ramos i9** ("CA" variant) — [how we found out](docs/01-device-identification.md) |
| **SoC** | Intel Atom **Z2580** "Clover Trail+" — x86, 32-bit, 2 cores / 4 threads, up to 2.0 GHz |
| **GPU** | PowerVR **SGX544MP2** |
| **RAM** | 2 GB |
| **Display** | 8.9" **1920×1200** IPS, panel `LTL089CL02` (MIPI-DSI) |
| **Touch** | FocalTech `ft5x0x` capacitive, 10-point |
| **Wi-Fi / BT** | Broadcom **BCM4330** (`bcmdhd`) |
| **Audio** | Cirrus Logic **CS42L73** codec |
| **Cameras** | OmniVision **OV5645** (rear) + **OV2675** (front) |
| **Power** | Charger `SMB347`, fuel gauge `MAX17047` |
| **Storage** | eMMC, `system` partition **1 GiB** |
| **Stock** | Android **4.2.2**, Linux **3.4.34**, OSIP signed boot, `droidboot` 0.5 bootloader |
| **New** | LineageOS **21** (Android 14), Linux **3.10.107** |

Full teardown of the hardware and partition layout: [docs/02-hardware-specs.md](docs/02-hardware-specs.md).

---

## How it was done, in one paragraph

The T1E has no device tree of its own, so we **forked a project for a phone built
on the same SoC family** — [`furkngld/lineage-21.0-asus-T00F`](https://github.com/furkngld/lineage-21.0-asus-T00F)
(ASUS Zenfone 5 / A500CG). That project had already solved the hardest parts for
this chip on Android 14: the real SGX544 graphics driver, hardware video decode,
and Houdini ARM translation. Our job was the **device-specific port** — the T1E's
panel, touch, sensors, Wi-Fi, audio, charger and cameras — on top of it. We built
the ROM on a Linux build host, achieved root on the stock bootloader, ran our
custom kernel with **kexec**, then spent most of the time debugging the first boot
and the hardware bring-up on the real tablet.

<p align="center"><img src=".github/assets/steps.svg" width="100%" alt="Eight steps: identify, choose a base, add drivers, build, root, start with kexec, debug, tune"></p>

```mermaid
timeline
  title December 2026
  24 Dec : Device identified as Ramos i9 : Stock ROM and partitions backed up : Kernel port and first ROM build
  25 Dec : Root on stock Android : Android 14 home screen : Audio, Bluetooth, hardware video
  26 Dec : Sleep and touch wake fixed : eMMC errors fixed : Memory and app-launch tuning
```

## Measured results

<p align="center"><img src=".github/assets/chart-jank.svg" width="100%" alt="Janky frames while scrolling. Home screen: 23-24% at 1920x1200, 13-14% at 1600x1000, 4-6% at 1280x800. Notification panel: 25-26%, 11%, 6-7%."></p>
<p align="center"><img src=".github/assets/chart-launch.svg" width="100%" alt="Cold launch, median of three runs. Opera 2.8 to 1.7 seconds, YouTube 4.8 to 3.0 seconds."></p>

Method and the rest of the numbers: [Performance tuning](docs/08-performance-tuning.md).

## Stock vs. this build

| | Stock (2013) | This build |
|---|---|---|
| Android | 4.2.2 "Jelly Bean" | **14** |
| Kernel | Linux 3.4.34 | Linux 3.10.107 |
| Base | OEM firmware | LineageOS 21, built from source |
| Graphics | SGX544, old driver | SGX544, current DDK (hardware) |
| Video | hardware H.264 decode | hardware H.264 decode |
| ARM apps | Houdini translation | Houdini translation |

---

## Documentation

Read these in order; each is a stage of the project.

| # | Stage | What's inside |
|---|---|---|
| 01 | [Device identification](docs/01-device-identification.md) | Proving the T1E is a Ramos i9; why that matters |
| 02 | [Hardware & partitions](docs/02-hardware-specs.md) | Full SoC/peripheral map, partition table, boot format |
| 03 | [Backup & recovery net](docs/03-backup-and-recovery.md) | What to save **before** touching anything, and how to roll back |
| 04 | [Building Android 14](docs/04-building-android-14.md) | Source sync, kernel port, device tree, producing the ROM |
| 05 | [Root & the bootloader](docs/05-root-and-bootloader.md) | The signed-bootloader problem and how a custom kernel actually runs |
| 06 | [First-boot debugging](docs/06-first-boot-debugging.md) | The five failures that kept it from booting, and the fixes |
| 07 | [Hardware bring-up](docs/07-hardware-bringup.md) | Display flicker, touch-after-sleep, eMMC, audio, Wi-Fi/BT, camera, charging |
| 08 | [Performance tuning](docs/08-performance-tuning.md) | Why it was slow, and the memory/scheduler/resolution work that fixed it |
| 09 | [Test results](docs/09-test-results.md) | what works, what's partial, what's still open |
| 10 | [AI-assisted workflow](docs/10-ai-workflow.md) | Which AI tool did what, and the (cleaned-up) prompts used |
| 11 | [Boot logo](docs/11-boot-logo.md) | Replacing the splash safely, without touching the signed boot image |
| 12 | [Porting to another device](docs/12-porting-to-another-device.md) | Another tablet or phone, older or newer Android, with or without AI |
|  — | [Glossary](docs/glossary.md) | Plain-language explanations: root, bootloader, kexec, OSIP, fastboot … |

**Also:** [First-run checklist](docs/first-run-checklist.md) ·
[FAQ](FAQ.md) ·
[Sources & credits](SOURCES.md) ·
[Security notes](SECURITY.md) ·
[Release downloads](RELEASES.md) ·
[Contributing](CONTRIBUTING.md)

---

## What's in this repository

```
docs/            Full written history, the porting playbook, first-run checklist (start here)
kernel/          Kernel port: patches, defconfig, build helper, later edits
platform/        Fixes to Android itself: ART, netd, SystemUI, sensors
device/          Device-tree overlay patch (on top of the T00F base project)
src/             Small C programs written for this project (root, kexec launcher, logo, diagnostics)
boot-logo/       Tools to generate a custom splash + boot animation
scripts/         The install / test / benchmark scripts used throughout (+ verify-downloads.sh)
CHANGELOG.md     Dated engineering log, newest first
FAQ.md           Common questions
SOURCES.md       Upstream projects, kernel sources, tools, research — all the pieces
SECURITY.md      Why this is a debug build, and how to harden it for daily use
RELEASES.md      The built kernel / recovery / boot images and how they're published
```

**Built binaries** (kernel `bzImage`, `recovery.img`, `boot.img`) are published on
the [Releases](../../releases) page, not committed to git. See
[RELEASES.md](RELEASES.md) for how to attach them.

---

## What is deliberately **not** here

For legal and privacy reasons, these are documented but never redistributed:

- **The full ROM `.zip` and `system` images** — too large for git, and they bundle
  components that cannot be redistributed. You build your own from the sources here.
- **Stock Casper/Ramos firmware** — copyrighted. Get it from the vendor; see
  [docs/03](docs/03-backup-and-recovery.md).
- **Google apps / Play Store (GApps/GMS)** — Google's, not ours to distribute. The
  approach is described; the binaries are not included.
- **Per-device secrets** — the tablet's `factory`/`config` partitions (Wi-Fi/BT MAC
  addresses, calibration), personal keys, build-host and network details. These stay
  on the owner's machine.

---

## Warnings before you try this

- **This can brick a device.** Everything here was done on a spare tablet whose data
  did not matter. Have the [recovery net](docs/03-backup-and-recovery.md) ready first.
- **Never flash another model's `IFWI`, `DnX` or `droidboot`.** The low-level
  firmware is board-specific; the wrong one is the one genuinely unrecoverable mistake.
  See [docs/03](docs/03-backup-and-recovery.md).
- **The bootloader-unlock / root step is device-specific and yours to perform.** This
  project documents *what happened* on this tablet; it is not an exploit kit. For a
  different device, use the published community tool for *that* device. See
  [docs/05](docs/05-root-and-bootloader.md).
- Everything in `scripts/` was written for this exact tablet and a build tree that is
  not shipped here. Read before running; treat them as worked examples, not a CLI.
- **This is a bring-up / debug build** (SELinux permissive, `adb` forced on, root
  present) — fine for development, not hardened for daily use. Harden it first:
  see [SECURITY.md](SECURITY.md).

## Help this project

Do you have a T1E, a Ramos i9 or a similar tablet? Send a
[device report](https://github.com/emrecapanogluu-wq/via-t1e-android-4.2-to-14/issues/new?template=device-report.yml). The open problems are listed
in [Contributing](CONTRIBUTING.md). If the guide helped you, a star makes it easier for
others to find.

## License

See [LICENSE](LICENSE). Original documentation, scripts and tooling are
MIT. Kernel patches are derivative works of the Linux kernel and are **GPL-2.0**.
The device-tree patch derives from the upstream LineageOS / `asus-T00F` project and
keeps its upstream license. This project is an independent, non-commercial effort and
is not affiliated with Casper, Ramos, ASUS, Google or the LineageOS project.

---

<p align="center">
  <a href="docs/12-porting-to-another-device.md">Port your own device</a> &nbsp;·&nbsp;
  <a href="FAQ.md">FAQ</a> &nbsp;·&nbsp;
  <a href="SOURCES.md">Sources &amp; credits</a> &nbsp;·&nbsp;
  <a href="docs/glossary.md">Glossary</a> &nbsp;·&nbsp;
  <a href="../../releases">Downloads</a>
</p>
