# cargo-binstall (`cargo-bins/cargo-binstall`)

**What it is:** Installs Rust **CLI tools from prebuilt binaries** instead of compiling with `cargo install` (minutes → seconds).

| | |
|---|---|
| **URL** | https://github.com/cargo-bins/cargo-binstall |
| **Stars** | ~2.7k |
| **Last push** | 2026-06-21 |
| **Install** | curl installer from repo README |

---

## Usage

```bash
cargo binstall cargo-nextest bacon cargo-deny typos-cli taplo-cli
```

Falls back to `cargo install` when no prebuilt artifact exists for your target.

---

## Why it matters

Bootstrapping a Rust dev environment without compiling 15 tools:

| cargo install | cargo binstall |
|---------------|----------------|
| 5–30 min | ~30 sec |

---

## brain-cli relevance

Use in README / onboarding:

```bash
cargo binstall just bacon cargo-nextest cargo-deny cargo-llvm-cov
```

**Install the installers first** — meta but worth it on a fresh Mac Studio.
