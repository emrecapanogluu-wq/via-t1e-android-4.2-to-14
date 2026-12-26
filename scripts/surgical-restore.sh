#!/bin/bash
# Put the stock system, boot and recovery images back. Leaves the partition table,
# factory, config, data, droidboot and IFWI alone.
# Usage: surgical-restore.sh <folder with the extracted stock images>
# The tablet must be in droidboot (fastboot) mode: adb reboot bootloader
set -euo pipefail
IMG="${1:?usage: surgical-restore.sh <stock image folder>}"
FB="${FASTBOOT:-fastboot}"
for f in RAMOSI9CA-system.img.gz RAMOSI9CA-boot.PV.bin RAMOSI9CA-recovery.PV.img; do
  [ -f "$IMG/$f" ] || { echo "missing: $IMG/$f" >&2; exit 1; }
done
"$FB" devices
read -r -p "Write stock system, boot and recovery? (yes/no) " a; [ "$a" = yes ] || exit 1
"$FB" flash system   "$IMG/RAMOSI9CA-system.img.gz"
"$FB" flash boot     "$IMG/RAMOSI9CA-boot.PV.bin"
"$FB" flash recovery "$IMG/RAMOSI9CA-recovery.PV.img"
"$FB" continue
