#!/usr/bin/env bash
# Headless load-time + peak-RSS benchmark for the production binary.
# Usage: scripts/bench.sh [binary] [runs]
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN="${1:-$ROOT/servo/target/production-stripped/servoshell}"
RUNS="${2:-3}"
PAGE="${BENCH_PAGE:-/tmp/servo-bench/index.html}"

[ -x "$BIN" ] || { echo "binary not found: $BIN" >&2; exit 1; }
[ -f "$PAGE" ] || { echo "bench page not found: $PAGE" >&2; exit 1; }

"$BIN" -z -x "file://$PAGE" >/dev/null 2>&1 || true

for url in "file://$PAGE" https://example.com https://en.wikipedia.org/wiki/Web_browser; do
    echo "== $url"
    for _ in $(seq "$RUNS"); do
        /usr/bin/time -f "  wall=%e s peakRSS=%M KB" "$BIN" -z -x "$url" >/dev/null
    done 2>&1 | grep -v GStreamer || true
done
