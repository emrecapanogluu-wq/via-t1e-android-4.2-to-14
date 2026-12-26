# Platform patches

Changes to Android 14 itself. Most are needed because the kernel is 3.10 or the graphics
driver is from 2013. They apply after the base project's own patches, in the order of
[`patches/series`](patches/series); [`rom/build.sh`](../rom/build.sh) does that.

| Patch | What it does |
|---|---|
| `art` | Uses the `memfd_create` backport in our kernel |
| `frameworks-av` | True picture height after a video changes resolution |
| `frameworks-base` | Icons and snapshots without hardware bitmaps, longer graphics cache, privileged permissions for updated Google apps (see [SECURITY](../SECURITY.md)) |
| `frameworks-native` | SurfaceFlinger keeps its render targets; hides a frame timing feature that crashed Unity games |
| `hardware-interfaces` | Removes buffer flags the 2013 graphics allocator rejects |
| `packages-apps-Camera2` | A photo listed twice is no longer deleted |
| `packages-inputmethods-LatinIME` | Turkish Q keyboard |
| `packages-modules-Connectivity` | Reads `ro.kernel.ebpf.supported` correctly |
| `platform_testing` | Empties one test module that needs a project we do not download |
| `system-extras` | `simpleperf` no longer blocks on device nodes |
| `system-libhidl` | Removes a one second wait per hardware service |

Our own image also had `libhwui` tuned with a recorded usage profile. The profile is not
included, so that library may be a little slower in your build.
