# rust-browser

A Servo-based browser experiment. This repo holds the build and benchmark
tooling plus the [Servo](https://github.com/servo/servo) checkout as a git
submodule; the browser itself is Servo's `servoshell`.

The current milestone is a measured, reproducible production build of
`servoshell` (fat LTO, `codegen-units=1`, `opt-level=3`, stripped) and a
baseline to catch regressions against. Full numbers and caveats live in
[BASELINE.md](BASELINE.md).

## Results at a glance

| Profile | Build | Binary | Idle RSS | `example.com` | Wikipedia |
|---|---|---|---|---|---|
| `release` (baseline) | 7m41s | 212 MB | 173 MB | 0.36 s / 217 MB | 1.84 s / 466 MB |
| `production-stripped` + `opt=3` | 14m35s | 133 MB | 161 MB | 0.33 s / 205 MB | 1.84 s / 455 MB |
| `production-stripped` (`opt=s`) | 11m28s | 106 MB | 157 MB | 0.37 s / 197 MB | 1.83 s / 444 MB |

`prod-fast` (middle row) is the recommended default: speed parity with
`release`, 37% smaller binary, faster cold start, 5–7% lower RSS.

## Quick start

```bash
# Clone with the Servo submodule
git clone --recurse-submodules https://github.com/ghazifardhan/rust-browser.git
cd rust-browser

# One-time Servo toolchain/dependency setup
cd servo && ./mach bootstrap && cd ..

# Reproducible production build + smoke test
scripts/build-production.sh

# Headless load-time / peak-RSS benchmark
scripts/bench.sh
```

`scripts/bench.sh` expects a local bench page at `/tmp/servo-bench/index.html`
(override with `BENCH_PAGE`) and accepts an optional binary path and run count:

```bash
scripts/bench.sh servo/target/production-stripped/servoshell 5
```

## Layout

| Path | Description |
|---|---|
| `servo/` | Servo checkout (submodule, pinned to `a8ba544ec`) |
| `scripts/build-production.sh` | Production build + smoke test |
| `scripts/bench.sh` | Headless load/RSS benchmark |
| `artifacts/` | Local build outputs (git-ignored; publish as release assets) |
| `BASELINE.md` | Full baseline, cross-browser comparison, caveats |

## Requirements

- Linux (tested on Linux Mint 22.1 / Ubuntu 24.04)
- Rust 1.99.1 (pinned by `servo/rust-toolchain.toml`)
- Servo bootstrap dependencies (`cd servo && ./mach bootstrap`)

Builds are large: `servo/target` is ~12 GB after both profiles.

## Status

This is not a product yet. `servoshell` is Servo's demo shell; a product shell
(tabs, address bar, downloads, settings, profile/session management), packaging,
sandboxing, crash reporting and accessibility are still open. See
[BASELINE.md](BASELINE.md#production-readiness).

## License

Licensed under either of

- Apache License, Version 2.0 ([LICENSE-APACHE](LICENSE-APACHE))
- MIT license ([LICENSE-MIT](LICENSE-MIT))

at your option.

The `servo/` submodule is licensed under MPL-2.0; see `servo/LICENSE`.
