#!/usr/bin/env bash
# Verify downloaded release images against SHA256SUMS.
# Download bzImage-t1e, recovery-t1e.img, boot-t1e.img and SHA256SUMS from the
# Releases page into one folder, then run this script from that folder.
set -eu
if [ ! -f SHA256SUMS ]; then
  echo "SHA256SUMS not found in $(pwd). Download it from the Releases page." >&2
  exit 1
fi
if command -v sha256sum >/dev/null 2>&1; then
  sha256sum -c SHA256SUMS
elif command -v shasum >/dev/null 2>&1; then
  shasum -a 256 -c SHA256SUMS
else
  echo "Need sha256sum or shasum." >&2; exit 1
fi
