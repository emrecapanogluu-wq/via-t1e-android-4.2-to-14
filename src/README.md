# Small C programs written for this project

These are the purpose-built helpers that run on the device. They are original work
(MIT, see [../LICENSE](../LICENSE)). They assume the T1E's layout and are meant to be
**read as reference**, not run blind on another device.

| File | What it does |
|---|---|
| `su.c` | Minimal `setuid` root helper, placed in a stock-based `system` image to establish root on the stock Android. See [docs/05](../docs/05-root-and-bootloader.md). |
| `t1e_init.c` | Early init shim on the kexec path. |
| `t1e_trampoline.c` | The kexec launcher: settles the stock drivers through early suspend, prepares the kernel command line, then `kexec -l` / `kexec -e` into our Android 14 kernel. Volume Up stays on stock; Volume Down starts recovery. |
| `t1e_postboot.c` | Post-boot bring-up: display sync, PowerVR service, and runtime tuning after the new kernel is up. |
| `vdc_dump.c` | Read-only dump of the display-controller (VDC) registers — the workhorse for the display-timing debugging in [docs/07](../docs/07-hardware-bringup.md). Writes nothing. |

> Note: `t1e_postboot.c` here is the project's own rewrite. The stock vendor's
> original post-boot source is **not** included (it's copyrighted vendor code).
