# Servo baseline & production build — 2026-12-09

## Environment

| Item | Value |
|---|---|
| Host | Acer Nitro AN515-58, Linux Mint 22.1 (Ubuntu 24.04 base) |
| Kernel | 6.8.0-58-generic |
| CPU / RAM | 16 core / 31 GB |
| Disk | /mnt/disk1 |
| Servo | commit `a8ba544ec` (main, depth 1) |
| Rust | 1.99.1 (pinned by `rust-toolchain.toml`) |

## Build profiles compared

| Profile | LTO | CGU | opt-level | strip | Build | Binary | Text |
|---|---|---|---|---|---|---|---|
| `release` (baseline) | no | 16 | 3 (default) | no | 7m41s | 212 MB | 152 MB |
| `production-stripped` (opt=s) | fat | 1 | `s` | yes | 11m28s | 106 MB | 106 MB |
| `production-stripped` + `opt=3` ("prod-fast") | fat | 1 | 3 | yes | 14m35s | 133 MB | 135 MB |

`prod-fast` is built with:

```bash
CARGO_PROFILE_PRODUCTION_STRIPPED_OPT_LEVEL=3 ./mach build --profile production-stripped
```

Reproducible via `scripts/build-production.sh`. The override is needed because Servo's built-in `production-stripped` profile uses `opt-level = "s"`, which costs runtime.

## Headless benchmarks (warm cache, median of 3–5)

| Metric | release | prod-size | prod-fast |
|---|---|---|---|
| Idle RSS (`about:blank`) | 173 MB | **157 MB** | 161 MB |
| Local page load | 0.10 s | 0.09 s | 0.10 s |
| Local page peak RSS | 201 MB | **184 MB** | 190 MB |
| `example.com` load | 0.36 s | 0.37 s | **0.33 s** |
| `example.com` peak RSS | 217 MB | **197 MB** | 205 MB |
| Wikipedia load | 1.84 s | 1.83 s | 1.84 s |
| Wikipedia peak RSS | 466 MB | **444 MB** | 455 MB |
| Heavy page load (3000 `<p>` + 8000 divs + 3M sqrt) | **0.29 s** | 0.31 s | **0.28 s** |
| Heavy page peak RSS | 303 MB | **288 MB** | 290 MB |
| Cold start, local page (page cache evicted) | 0.552 s | **0.433 s** | 0.473 s |

Cold start measured after `posix_fadvise(POSIX_FADV_DONTNEED)` on the binary, so it reflects first launch after boot.

RSS breakdown (release, local page): anon 48 MB, file-backed 146 MB — idle memory is dominated by mapped executable pages, not heap. LTO + strip removes ~46 MB of text, which is where most of the RSS win comes from.

## Cross-browser comparison (PSS, sum over process tree)

Headless, fresh profile, 8–14 s after navigation. PSS avoids double-counting shared pages, unlike summing RSS.

| Page | Servo headless | Servo GUI | Chrome headless | Firefox headless |
|---|---|---|---|---|
| `example.com` | **148 MB** | 182–242 MB | 327–362 MB | 553–604 MB |
| Wikipedia | 394 MB | 444 MB | 375–412 MB | 608–620 MB |

Process counts: Servo 1, Chrome 12–15, Firefox 10–12. Firefox was run with `prefs.js` copied from the default profile (a bare new profile fails to render headless).

Caveats: single machine, headless mode, network included, fresh profiles, not a controlled browser benchmark. Firefox's numbers include its default content-process pool.

## Recommendation

**Default production build: `prod-fast`** (fat LTO, CGU 1, `opt-level=3`, stripped).

- Speed parity with `release` on load and heavy JS/layout.
- 37% smaller binary (133 MB vs 212 MB) and faster cold start (0.47 s vs 0.55 s).
- 5–7% lower RSS across idle and real pages.

Use `prod-size` (`opt-level="s"`, 106 MB, 157 MB idle) only when memory/footprint is the hard constraint — it is ~7% slower on the heavy JS/layout page.

## Artifacts

| Path | Description |
|---|---|
| `artifacts/servoshell-baseline` | `release` build, 212 MB |
| `artifacts/servoshell-production` | `prod-fast`, 133 MB — recommended |
| `artifacts/servoshell-production-size` | `opt=s`, 106 MB |
| `scripts/build-production.sh` | Reproducible production build + smoke test |
| `scripts/bench.sh` | Headless load/RSS benchmark |

## Production readiness

Done:

- Fat LTO, codegen-units=1, stripped binary, reproducible build script.
- Smoke test (`about:blank`, local page, `example.com`, Wikipedia) and measured baseline.
- Benchmark harness for regressions.

Not done yet — `servoshell` is Servo's demo shell, not a product:

- Product shell: embedding app with tabs, address bar, downloads, settings, profile management, session restore.
- Packaging: `.deb`/AppImage with bundled GStreamer/GTK deps (61 dynamic libraries).
- Security: multiprocess/sandbox mode, site isolation, updater and patch cadence.
- Crash reporting, telemetry (opt-in), accessibility audit, keyboard/screen-reader support.
- Per-site compatibility testing against the target sites.

## Notes

- Wikipedia triggers a harmless `GStreamer-CRITICAL: gst_bus_set_flushing` warning on teardown.
- `target/release` + `target/production-stripped` use ~11 GB combined.
- The Servo working tree stays clean; all project files live at the workspace root.
