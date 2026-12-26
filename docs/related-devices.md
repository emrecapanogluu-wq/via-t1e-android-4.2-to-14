# Related devices

Hardware close to the T1E. **Only the Casper VIA T1E was tested here.** Do not flash files
from this repository on the others. Use the patches and notes as a starting point.

| Device | How it is related | Source |
|---|---|---|
| **Casper VIA T1E** | The tablet in this project | Tested |
| **Ramos i9** | The original of the T1E | [How we found out](01-device-identification.md) |
| **Flipkart XT901** | Another Ramos i9 rebrand | [alef78's kernel notes](https://github.com/alef78/x86_ramos_i9_kernel) |
| **Acer Iconia A1-830** | "Very similar to Ramos i9 except touch screen", according to alef78 | [Same notes](https://github.com/alef78/x86_ramos_i9_kernel) |
| **ASUS Zenfone 5 (T00F / A500CG)** | Same chip family. Our Android 14 base comes from it | [Base project](https://github.com/furkngld/lineage-21.0-asus-T00F) |

> A rebrand can still have different low-level firmware. Never copy IFWI, DnX or
> `droidboot` between these devices.

Do you have one of them? A [device report](https://github.com/emrecapanogluu-wq/via-t1e-android-4.2-to-14/issues/new?template=device-report.yml)
helps the next person, even if nothing booted.
