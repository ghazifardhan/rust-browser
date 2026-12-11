#!/usr/bin/env bash
# Launch the Liquid Glass Rust browser (automatically picks the newest build
# and wires up SERVO_RESOURCES_PATH so `servo:newtab` always works).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export SERVO_RESOURCES_PATH="$ROOT/servo/resources"

if [ -n "${SERVO_BIN:-}" ]; then
    BIN="$SERVO_BIN"
else
    REL="$ROOT/servo/target/release/servoshell"
    PROD="$ROOT/servo/target/production-stripped/servoshell"
    if [ -x "$REL" ] && [ -x "$PROD" ]; then
        if [ "$REL" -nt "$PROD" ]; then
            BIN="$REL"
        else
            BIN="$PROD"
        fi
    elif [ -x "$REL" ]; then
        BIN="$REL"
    elif [ -x "$PROD" ]; then
        BIN="$PROD"
    else
        echo "No servoshell binary found. Run 'cd servo && ./mach build --release' first." >&2
        exit 1
    fi
fi

if [ "$#" -eq 0 ]; then
    exec "$BIN" servo:newtab
else
    exec "$BIN" "$@"
fi
