# Miri (`rust-lang/miri`)

**What it is:** An **interpreter for Rust MIR** (mid-level IR) that detects **undefined behavior** in `unsafe` code — out-of-bounds, use-after-free, bad aliasing, data races, leaks.

| | |
|---|---|
| **URL** | https://github.com/rust-lang/miri |
| **Stars** | ~6.4k |
| **Last push** | 2026-06-23 |
| **Install** | `rustup component add miri` (nightly) |
| **License** | Apache-2.0 |

---

## Why it's not “out of the box”

Miri is official Rust project tooling but **not** in the default toolchain. You install it as a **nightly component** and run tests through interpretation — not native code.

```bash
rustup +nightly component add miri
cargo +nightly miri test
cargo +nightly miri run
```

---

## What it catches

- Invalid pointer use, alignment violations
- Stacked Borrows / Tree Borrows aliasing violations
- Data races in `unsafe` concurrent code
- Memory leaks (with `-Zmiri-permissive-provenance` flags tunable)

**Does not:** replace normal tests; slow (10–100×+); limited FFI/syscall support.

---

## Flags

Tune via `MIRIFLAGS`:

```bash
MIRIFLAGS="-Zmiri-tree-borrows" cargo +nightly miri test
```

Cross-target interpretation works (e.g. Linux target on macOS host).

---

## brainstem relevance

| Use | When |
|-----|------|
| Vet `unsafe` in `brain-core` | Custom allocators, mmap, raw pointers |
| Skip for pure safe Rust | Parser/VM without `unsafe` — clippy + tests enough for v1 |
| Not for BrainScript user code | `.bs` runs in VM; Miri tests the VM implementation |

**Article hook:** Miri is the “wait, rustc doesn't catch that?” tool — it finds UB that passes `cargo test`.

---

## Pair with

- **loom** — concurrency logic design; Miri — UB in `unsafe` impl
- **cargo-fuzz** — find inputs; Miri — explain why they're UB
