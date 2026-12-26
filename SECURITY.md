# Security notes

## This is a bring-up / debug build

The ROM and the on-device helpers in this repository reflect the **debugging
configuration** used to get Android 14 working on the T1E. That build deliberately
loosens several protections so the device can be inspected over `adb`/`dmesg`. **Do
not ship or daily-drive it as-is.** Before a non-debug build, harden the following.

### Hardening checklist for a daily-use / release build

| Debug setting (where) | Why it's loose now | Change for release |
|---|---|---|
| `androidboot.selinux=permissive` (`src/t1e_trampoline.c` command line) | SELinux is in **permissive** mode on every boot, so policy denials only log instead of blocking. Needed during bring-up. | Default to **enforcing**: remove `permissive` from the command line and fix the resulting denials. Gate any permissive path behind an explicit debug flag (`#ifdef T1E_DEBUG`) or a physical-button debug boot. |
| adb key seeding + forced adb (`src/t1e_postboot.c`: `adb_keys_t1e` → `/data/misc/adb/adb_keys`, `sys.usb.config=adb`) | Pre-authorizes a host key and forces `adb` on, skipping the "authorize this computer?" prompt — so a captured device log could be pulled without touching the screen during bring-up. | **Remove** the key seeding and the forced-adb props from normal builds. Compile them only under an explicit debug flag or require `ro.debuggable=1`, and let users authorize hosts through the standard prompt. Fail the image build if `adb_keys_t1e` is present in a release image. |
| `ro.debuggable` / root `su` in `system` | Root helper (`src/su.c`) is present for bring-up. | Not for a release image. Remove `su` and set `ro.debuggable=0` for a locked-down build. |
| Critical shutdown disabled in `t1e_thermal.sh` | The script lowers the CPU clock, but at critical temperature it only logs. | Restore the shutdown before unattended use (see [docs/07](docs/07-hardware-bringup.md)). |
| Google Play services and Play Store get every privileged permission they request (`platform/patches/frameworks-base.patch`) | The old x86 Play services in `system` do not list the permissions Android 14 added. | Drop that part of the patch if you do not install Google apps. |
| Kernel audit off by default (`kernel/history/kernel19.sh`, in the published kernel) | With SELinux permissive, thousands of denial lines were using CPU time in `logd`. | Boot with `audit=1`, or drop that edit, once SELinux is enforcing. |

> **No key material is shipped in this repository.** `adb_keys_t1e` is a build-time
> artifact of the *system image* (which this repo does not include). The code here
> only references the path; there is no pre-authorized key, private key or credential
> committed. If you create one for your own debug build, keep it out of version
> control and out of any release image.

## What this repository deliberately excludes

Per-device secrets never belong in a public repo and are not here: the device
serial, Wi-Fi/BT MAC addresses, the `factory`/`config` calibration partitions,
personal adb keys, and network details. Host names in the published images are
generic placeholders. The stock firmware and
Google apps are excluded for copyright, not only size. See the
[README](README.md#what-is-deliberately-not-here).

## Reporting

This is a personal, non-commercial hobby project for a specific end-of-life tablet.
There is no coordinated-disclosure process; open an issue for anything you spot.
