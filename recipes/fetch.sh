#!/usr/bin/env bash
# Copyright The Phorepoc Authors
# SPDX-License-Identifier: BSD-2-Clause
# fetch.sh -- download + verify the pinned tarballs into dl/ (gitignored)
set -eu
cd "$(dirname "$0")/.."; . recipes/pins.sh; mkdir -p dl
for p in DBUS DBUSGLIB; do u=$(eval echo \$${p}_URL); s=$(eval echo \$${p}_SHA256); f=dl/$(basename "$u")
  [ -f "$f" ] || curl -sSfL --connect-timeout 20 --speed-limit 1024 --speed-time 30 --retry 5 --retry-delay 5 --retry-all-errors -o "$f" "$u"; echo "$s  $f" | sha256sum -c -; done
