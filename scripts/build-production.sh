#!/usr/bin/env bash
# Production build: fat LTO, codegen-units=1, opt-level=3, stripped.
# Requires the Servo checkout at ../servo and its bootstrap deps.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT/servo"

# Servo's built-in `production-stripped` profile uses opt-level="s".
# Override to 3: same size win from LTO+strip, no runtime slowdown.
export CARGO_PROFILE_PRODUCTION_STRIPPED_OPT_LEVEL=3

./mach build --profile production-stripped

BIN="target/production-stripped/servoshell"
test -x "$BIN"
echo "built: $ROOT/servo/$BIN ($(stat -c%s "$BIN") bytes, $(file -b "$BIN" | cut -d, -f5-))"

"$BIN" -z -x about:blank
echo "smoke test: ok"
