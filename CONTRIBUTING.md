# Contributing

Reports and fixes are welcome, in English or Turkish.

## What helps most

- **A device report** from a T1E, a Ramos i9 or a [related device](docs/related-devices.md).
- **Open problems:** standby drain (about 193 mA), fuel-gauge accuracy, YouTube stalls on
  rotation, camera stability. Details are in [Test results](docs/09-test-results.md).
- **Corrections** to the [porting guide](docs/12-porting-to-another-device.md), with a source.

## Before you post a log

Remove serial numbers, MAC addresses, IMEI numbers and account names. Never upload your
`factory` or `config` partition.

## Pull requests

1. Change one thing per pull request.
2. Say which device you tested on, and what you measured or saw.
3. If you did not test it on a device, say so.
4. Do not add stock firmware, Google apps or other closed files.

Kernel patches are GPL-2.0. Documentation and scripts are MIT. See [LICENSE](LICENSE).
