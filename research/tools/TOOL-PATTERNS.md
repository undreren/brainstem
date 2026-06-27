# Tooling patterns — beyond the Rust toolchain

How popular third-party tools compose. Written for **brain-cli** local dev and CI.

---

## 1. Layers of the workflow

```text
edit → fast feedback → test → harden → ship
         bacon/nextest    miri/fuzz    deny/audit    binstall/cross
```

| Phase | Tools | brain-cli when |
|-------|-------|----------------|
| **Edit loop** | bacon, watchexec, just | Once `src/` workspace exists |
| **Unit/integration** | nextest, insta, proptest | Parser + `braind` gRPC tests |
| **Unsafe / concurrency** | miri, loom | If `brain-core` uses `unsafe` or lock-free state |
| **Coverage / gaps** | cargo-llvm-cov, cargo-mutants | Before Phase 1 ships |
| **Dependencies** | cargo-deny (or audit) | Any external crate in workspace |
| **Build speed** | sccache, mold, cargo-chef | CI + Mac Studio local builds |
| **Runtime debug** | tokio-console | `braind` async task stalls |
| **Repo hygiene** | typos, taplo | ICM docs + `Cargo.toml` |

---

## 2. Recommended brain-cli stack (phased)

### Day one (workspace bootstrap)

| Tool | Why |
|------|-----|
| **just** | `just check`, `just test`, `just doc` — nicer than Makefile for Rust |
| **taplo** | Format/lint all `Cargo.toml` / config TOML |
| **typos** | Catch typos in HANDOVER, BrainScript examples, diagnostics |
| **cargo-binstall** | Install nextest, bacon, deny without compile wait |

### When code lands

| Tool | Why |
|------|-----|
| **bacon** | Tight loop on `brain-script` + `brain-core` |
| **nextest** | Integration tests against `braind` (see [nextest](../repos/nextest.md)) |
| **insta** | Parser snapshots, BrainIR JSON, CLI output |
| **miette** | Already planned for diagnostics — pairs with insta for error snapshots |

### Before collaborators / releases

| Tool | Why |
|------|-----|
| **cargo-deny** | License + advisory gate on workspace deps |
| **cargo-llvm-cov** | Coverage on parser + privilege checker |
| **cargo-semver-checks** | If you publish `brain-proto` or libs to crates.io |

### If you use `unsafe` or custom concurrency

| Tool | Why |
|------|-----|
| **miri** | `cargo +nightly miri test` on `brain-core` |
| **loom** | Only if you write lock-free session/state code (probably defer) |

### CI (Mac Studio + GitHub Actions)

| Tool | Why |
|------|-----|
| **sccache** or GHA cache | Share `target/` across runs |
| **cargo-chef** | If Docker image for `braind` |
| **mold** | Link speed on Linux CI (`RUSTFLAGS="-C link-arg=-fuse-ld=mold"`) |
| **cross** | Only if you target non-macOS before Phase 2 |

---

## 3. Tool relationships (don't duplicate)

| Instead of | Use | Notes |
|------------|-----|-------|
| cargo-watch | **bacon** or **watchexec** | cargo-watch archived |
| cargo-audit alone | **cargo-deny** | Deny includes advisories + more; audit still fine for minimal CI |
| cargo-tarpaulin (macOS pain) | **cargo-llvm-cov** | LLVM coverage is rustc-native |
| criterion alone for micro-bench | criterion + optional **iai-callgrind** | iai for deterministic CPU; skip unless hot path proven |
| `cargo test` for big suites | **nextest** | Process isolation for daemon tests |

---

## 4. rustup components vs cargo installs

| Kind | Examples | Install |
|------|----------|---------|
| **rustup component** | miri, clippy, rustfmt, llvm-tools (for cov) | `rustup component add miri` |
| **cargo install** | bacon, deny, nextest, expand | slow; prefer **cargo-binstall** |
| **System package** | mold | `brew install mold` on macOS |

---

## 5. What “popular” means here

| Tier | Examples |
|------|----------|
| **Very widely adopted** | just, mold, sccache, insta, proptest, clippy-adjacent deny |
| **Standard in serious Rust shops** | nextest, miri, bacon, cargo-llvm-cov |
| **Power-user / situational** | loom, cargo-mutants, cargo-fuzz, tokio-console |

All tools in this folder are **legitimately used** in production Rust — none are random crates. Stars range from ~800 (cargo-hack) to 34k (just).

---

## 6. Example `justfile` sketch

```just
# brain-cli development recipes

default:
    just check

check:
    cargo check --workspace

test:
    cargo nextest run

cov:
    cargo llvm-cov nextest --html

deny:
    cargo deny check

miri:
    cargo +nightly miri test -p brain-core

bacon:
    bacon
```

---

## Read order

1. [just](just.md) + [bacon](bacon.md) — daily driver
2. [miri](miri.md) — if you're curious from that article
3. [cargo-deny](cargo-deny.md) — before adding deps
4. [cargo-llvm-cov](cargo-llvm-cov.md) + [insta](insta.md) — when tests exist
5. [sccache](sccache.md) + [mold](mold.md) — when builds hurt
