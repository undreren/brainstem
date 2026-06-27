# bacon (`Canop/bacon`)

**What it is:** **Background code checker** — runs `cargo check`, `clippy`, `test`, or `run` on file save; shows a clean **TUI** with errors.

| | |
|---|---|
| **URL** | https://github.com/Canop/bacon |
| **Stars** | ~3.3k |
| **Last push** | 2026-06-23 |
| **Install** | `cargo binstall bacon` |

---

## Usage

```bash
bacon                    # default job: check
bacon test               # run tests on save
bacon --job clippy       # custom job from bacon.toml
```

In the TUI: **`t`** for tests, **`n`** for nextest (if configured), **`r`** for run.

---

## vs cargo-watch

**cargo-watch is archived.** bacon is the Rust-native replacement with better output rendering. For non-Rust commands, use [watchexec](watchexec.md).

---

## Config (`bacon.toml`)

Define jobs for workspace members, env vars, arguments — e.g. `cargo check -p brain-script`.

---

## brainstem relevance

Run in `src/` while building parser:

```bash
cd src && bacon --job check-brain-script
```

Pairs with **nextest** for test-on-save without drowning in `cargo test` output.

**The “10× faster feedback loop” tool** from Rust YouTube/twitter — legit for daily dev.
