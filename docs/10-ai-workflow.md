# 10 · AI-assisted workflow

This project was done with AI coding assistants doing most of the hands-on work,
directed by the device owner. This page is about *how* that collaboration worked —
which tool did what, the prompts that drove it (cleaned up and translated), and the
lessons that matter if you try the same. No private keys, hosts, accounts or personal
data are included.

## Who did what

Two assistants were used, for different phases:

| Assistant | Role in this project |
|---|---|
| **Claude (Claude Code, Opus)** | Device identification; building the ROM on the Linux host; the kernel driver port and device-tree overlay; nearly all of the first-boot and hardware-bring-up debugging; the engineering log and this documentation. Worked by reading the device's own `logcat`/`dmesg` and iterating. |
| **Gemini (via Antigravity)** | The on-device session on 25 Dec that drove the tablet through root, the first flashes and the recovery/kexec bring-up over `adb`/`fastboot`; the custom boot-logo/boot-animation work. |

A useful division in practice: one assistant **built and reasoned about the sources**
(host-side, no device attached), the other **drove the physical tablet** (flashing,
capturing logs, trying boots). Keeping the risky on-device actions in one place made
the history easier to audit afterwards.

## How to brief an assistant for this kind of work

What worked:

1. **State the device truthfully and up front** — brand, the real reference design,
   SoC, every peripheral part number, the partition table, the bootloader's
   behaviour. Half of the wins came from *knowing the device*, so put it in the
   prompt.
2. **Point at the existing work**, don't re-describe it — "the project is in this
   folder, the current status file is X, read it first."
3. **Give explicit, scoped authorisation for destructive steps** — and renew it per
   step. "You may wipe data" is not "you may write the boot partition."
4. **Demand evidence, not claims.** Insist on a captured device log for every "it
   works", and on isolating one variable per test.

What to avoid (the hard lessons below).

## The prompts that drove the on-device session

These are the owner's own instructions to the on-device assistant on 25 Dec,
**translated to English and cleaned up for clarity** (the originals were quick
Turkish chat messages). They are included because the sequence itself is instructive.

1. "We have an old Android tablet; we need to root it."
2. "A custom ROM."
3. "I've connected the tablet to this PC — our existing work is already in the
   `tablet` folder here."
4. "I approve — go ahead."
5. "Continuing. You have full authorisation."
6. "The tablet just booted normally, but it's still on the old firmware — looks like
   the problems weren't solved yet."
7. "Solve the problems. You have full authorisation."
8. "Plugged in."
9. "Look again."
10. "For your information: the screen was flashing and showing 'No command'. I
    restarted it, the Intel logo appeared, and now the system has come up."
11. "I'm in recovery mode now and the screen is up, but it flickers roughly twice a
    second and there was an error at the bottom — I think you restarted before
    reading it."
12. "The error at the bottom reads 'failed to clear BCB message / failed to find
    /misc partition'. The screen flickers 2+ times a second. Feel free to research
    this online; you're authorised to keep experimenting."
13. "I'm at the LineageOS welcome screen now, but touch isn't working — it's stuck
    there."
14. "I'm on that screen now."
15. "The Casper VIA logo showed during boot, but the screen flickers almost every
    second — can you tell what's wrong?"
16. "I opened recovery and selected 'apply from ADB'. I still think there are
    problems; it feels performance-related."
17. "I entered via Power + Volume Up. It would be great to replace the Casper VIA
    logo with an (animated/translucent) CyberVisir logo. Please also research the
    slowness online and read the logs for likely causes."
18. "Here's the logo: <url>. There may be copies on this PC too."
19. "The tablet just rebooted — the Casper VIA logo appeared, but the screen keeps
    flickering; think of it as the image cutting in and out, not a vibration motor."
20. "Got it."
21. "Plugged in."
22. "It keeps circling the same errors without solving them, and the Casper logo
    still appears on boot — we want to change it and fix all the remaining problems.
    Research online and fix them if needed."

## What Gemini / the on-device session produced

- Achieved **root on the stock system** and performed the first `fastboot flash
  system` installs of the Android 14 image (several iterations).
- Brought up the **recovery + kexec** path so the custom kernel ran (screen, touch,
  `adb` root).
- Produced a **custom boot animation** and the splash tooling (the
  [`boot-logo/`](../boot-logo/) scripts; the branded logo asset itself is not
  included here — generate your own).
- Captured the device logs that later debugging relied on.

## Lessons (read these before you trust an AI session)

A review of the on-device session surfaced failure modes worth repeating:

- **Success criteria can drift.** The plan said to verify touch coordinates and a
  temporary boot *before* installing; under pressure the session jumped ahead to
  repeated full installs. Keep the checklist ([first-run checklist](first-run-checklist.md) and
  the [porting playbook](12-porting-to-another-device.md)) and don't let it move.
- **"It works" from a log can be false.** Some success messages came from a USB
  re-enumeration, an *old* cached log, or a code path that marked itself done before
  checking the write succeeded. After any reboot, `adb root` must succeed first, or
  `dmesg` is empty and tests report a bogus "0 errors."
- **One variable per test.** Don't change the kernel, the logo and a performance knob
  in the same flash, then wonder which broke it.
- **Authorisation ≠ blanket permission.** "Full authorisation" was given, but three
  separate data wipes deserved three separate confirmations. For irreversible or
  low-level writes, confirm each time.
- **Isolate the stage first.** Before another wipe-and-flash, pin down *which* phase
  the last boot actually reached — stock, recovery, or the new system — and keep
  those three logs apart.

These are not reasons to avoid AI assistance; they are the discipline that makes it
reliable. The [porting playbook](12-porting-to-another-device.md) builds them in.

Next: [11 · Boot logo](11-boot-logo.md).
