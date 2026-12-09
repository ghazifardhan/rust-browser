# Contributing

Thanks for taking a look. This repo is small: build/benchmark tooling around a
pinned Servo submodule. Most browser changes belong upstream in
[servo/servo](https://github.com/servo/servo).

## Setup

```bash
git clone --recurse-submodules https://github.com/ghazifardhan/rust-browser.git
cd rust-browser
(cd servo && ./mach bootstrap)
```

If you cloned without submodules:

```bash
git submodule update --init --recursive
```

## Making changes

- Keep changes to the scripts minimal and portable across Linux distros.
- If you change the build profile, benchmark before/after with
  `scripts/bench.sh` and update [BASELINE.md](BASELINE.md) with the numbers.
- Never commit binaries from `artifacts/` or `servo/target/`; both are
  git-ignored. Binaries are published as release assets instead.
- Servo submodule changes should be made upstream, then the submodule pointer
  bumped in a dedicated commit with the upstream commit hash in the message.

## Before opening a PR

- `shellcheck scripts/*.sh` passes.
- `scripts/build-production.sh` succeeds if you touched the build profile.
- Benchmark results are included in the PR body for performance changes.

## Commits

- One logical change per commit.
- Subject in the imperative mood, 72 characters or fewer.
- Explain *why* in the body, not just *what*.

## License

By contributing, you agree that your contributions are licensed under the
project's MIT OR Apache-2.0 dual license.
