#!/bin/sh
# Same source and manifest identity as ecosystem/toolchain verify-stdlib.
set -eu
cd "$1"
sum=$(find src gritpack.toml -type f -print0 | LC_ALL=C sort -z | xargs -0 sha256sum | sha256sum)
[ "${sum%% *}" = f8c62da43d9c09ecf68c722662431b315547a1fb566da431aaa9ed69c8701315 ] || {
  echo 'Workspace sources differ from published @oberon/stdlib 1.0.0' >&2
  exit 1
}
