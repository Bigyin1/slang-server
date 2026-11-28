#!/usr/bin/env bash
# SPDX-FileCopyrightText: Hudson River Trading
# SPDX-License-Identifier: MIT
set -euo pipefail
export LC_ALL=C

binary=${1:?Usage: check-glibc-2.17.sh ELF_BINARY}
readelf_tool=${READELF:-readelf}
versions=$("$readelf_tool" --version-info --wide "$binary" |
  grep -oE 'GLIBC_[[:alnum:]_.]+' | sort -u)

# Reject named requirements such as GLIBC_PRIVATE as well as newer versions.
for symbol in $versions; do
  if [[ ! "$symbol" =~ ^GLIBC_([0-9]+)\.([0-9]+)(\.([0-9]+))?$ ]] ||
    (( BASH_REMATCH[1] != 2 || BASH_REMATCH[2] > 17 ||
       (BASH_REMATCH[2] == 17 && ${BASH_REMATCH[4]:-0} > 0) )); then
    echo "Unsupported glibc requirement: $symbol (maximum GLIBC_2.17)" >&2
    exit 1
  fi
done

dynamic=$("$readelf_tool" --dynamic --wide "$binary")
if grep -E '\((RPATH|RUNPATH)\)' <<<"$dynamic"; then
  echo 'The binary must not depend on a toolchain search path' >&2
  exit 1
fi

libraries=$(sed -n 's/.*(NEEDED).*\[\([^]]*\)\].*/\1/p' <<<"$dynamic")
test -n "$libraries"
for library in $libraries; do
  case "$library" in
    libc.so.6|libm.so.6|libpthread.so.0|librt.so.1|libdl.so.2|ld-linux-x86-64.so.2) ;;
    *)
      echo "Unexpected dynamic dependency: $library" >&2
      exit 1
      ;;
  esac
done
printf 'Verified glibc requirements <= 2.17 and no external runtime libraries\n'
