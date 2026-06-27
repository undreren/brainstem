# cargo-llvm-cov (`taiki-e/cargo-llvm-cov`)

**What it is:** **Source-based code coverage** using LLVM's `-C instrument-coverage` — the modern replacement for tarpaulin on most platforms.

| | |
|---|---|
| **URL** | https://github.com/taiki-e/cargo-llvm-cov |
| **Stars** | ~1.4k |
| **Last push** | 2026-06-03 |
| **Install** | `cargo binstall cargo-llvm-cov` |

---

## Prereq

```bash
rustup component add llvm-tools-preview
```

---

## Usage

```bash
cargo llvm-cov                    # summary
cargo llvm-cov --html             # report
cargo llvm-cov nextest            # with nextest
cargo llvm-cov --fail-under-lines 80
```

---

## vs tarpaulin

| llvm-cov | tarpaulin |
|----------|-----------|
| rustc-native instrumentation | ptrace-based |
| Works on macOS ARM well | macOS historically flaky |
| Official LLVM | Third-party binary injection |

---

## brainstem relevance

Target high coverage on:

- `brain-script` parser + privilege checker
- `brain-core` VM opcodes

Pair with **insta** for line coverage + snapshot correctness.
