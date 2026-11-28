#!/usr/bin/env bash
# SPDX-FileCopyrightText: Hudson River Trading
# SPDX-License-Identifier: MIT
set -euo pipefail

prefix=${1:?Usage: install-glibc-2.17-toolchain.sh OUTPUT_DIR}
downloads=$(mktemp -d)
trap 'rm -rf "$downloads"' EXIT
mkdir -p "$prefix"

checksum=(sha256sum -c -)
if ! command -v sha256sum >/dev/null; then
  checksum=(shasum -a 256 -c -)
fi

# The conda-forge GCC 14.3.0 development archives target glibc 2.17.
while read -r package sha256; do
  archive="$downloads/$package.conda"
  curl --fail --silent --show-error --location --retry 3 \
    "https://conda.anaconda.org/conda-forge/noarch/$package.conda" -o "$archive"
  printf '%s  %s\n' "$sha256" "$archive" | "${checksum[@]}"
  unzip -p "$archive" 'pkg-*.tar.zst' | zstd -dc | tar -xf - -C "$prefix"
done <<'PACKAGES'
sysroot_linux-64-2.17-h0157908_18 69ab5804bdd2e8e493d5709eebff382a72fab3e9af6adf93a237ccf8f7dbd624
kernel-headers_linux-64-3.10.0-he073ed8_18 a922841ad80bd7b222502e65c07ecb67e4176c4fa5b03678a005f39fcc98be4b
libgcc-devel_linux-64-14.3.0-h4fb2b3d_20 ebd967bffedd738d00278917a00a10ad4e48b345931fd8591a670efdedd5e975
libstdcxx-devel_linux-64-14.3.0-h613c36d_20 3802204dce9684a75fa102d9f919d3ded09bf9a9828502637ccb7f5ae6a060db
PACKAGES
