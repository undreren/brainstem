# sccache (`mozilla/sccache`)

**What it is:** **Compiler cache** for Rust (and C/C++) — wraps `rustc` via `RUSTC_WRAPPER`, stores object files locally or in S3/GCS/Redis.

| | |
|---|---|
| **URL** | https://github.com/mozilla/sccache |
| **Stars** | ~7.4k |
| **Last push** | 2026-06-19 |
| **Install** | `cargo binstall sccache` or brew |

---

## Setup

```bash
export RUSTC_WRAPPER=sccache
cargo build
sccache --show-stats
```

CI: point to S3/GHA cache backend; share across runners.

---

## When it helps

| Helps | Doesn't help |
|-------|----------------|
| CI cold builds | Warm local incremental `target/` |
| Switching branches | Tiny single-crate projects |
| Team shared cache | First compile still compiles |

---

## vs cargo-chef

| sccache | cargo-chef |
|---------|------------|
| Any build | Docker layer caching |
| Granular rustc invocations | Pre-build deps as image layer |

Use **both** in heavy Docker CI if needed.

---

## brain-cli relevance

Worth it when workspace hits 10+ crates or CI runs on every push. Mac Studio local dev may not need it until compile times hurt.
