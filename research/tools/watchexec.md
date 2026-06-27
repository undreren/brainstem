# watchexec (`watchexec/watchexec`)

**What it is:** **Language-agnostic file watcher** — run any command when files change (with debounce, filters, process management).

| | |
|---|---|
| **URL** | https://github.com/watchexec/watchexec |
| **Stars** | ~7.0k |
| **Last push** | 2026-06-19 |
| **Install** | `cargo binstall watchexec-cli` |

---

## Usage

```bash
watchexec -e rs,toml cargo check
watchexec --restart -- cargo run -p braind
```

Absorbed **cargo-watch** maintainership — recommended general-purpose watcher.

---

## vs bacon

| bacon | watchexec |
|-------|-----------|
| Rust/cargo-native TUI | Any command |
| Built-in jobs (check, clippy, nextest) | You compose |
| Best for Rust edit loop | Best for proto regen, mixed stacks |

---

## brain-cli relevance

Use when bacon isn't enough:

```bash
# regen tonic on proto change
watchexec -w proto -- cargo build -p brain-proto
```

**bacon** for daily Rust; **watchexec** for custom pipelines.
