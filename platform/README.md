# Platform patches

Small fixes to Android 14 itself, needed because the kernel is 3.10.

| File | Project | What it does |
|---|---|---|
| `art-memfd.patch` | `art` | Lets ART use the `memfd_create` backport in our kernel |
| `art-anybuild.py` | `art` | Follow-up: accepts any 3.10.107 build instead of one build stamp |
| `netd-property.patch` | `netd` | Reads `ro.kernel.ebpf.supported` correctly |
| `ui-hardware-bitmap.patch` | `frameworks/base` | Navigation bar icons without hardware bitmaps |
| `sensors-accel-path.patch` | T1E sensor HAL | Correct sysfs path for the accelerometer |

The source paths inside `art-anybuild.py` are from the original build host.
