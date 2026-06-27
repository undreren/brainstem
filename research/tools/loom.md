# loom (`tokio-rs/loom`)

**What it is:** **Concurrency model checker** — exhaustively explores thread interleavings for code using loom's versions of `Atomic`, `Mutex`, `UnsafeCell`.

| | |
|---|---|
| **URL** | https://github.com/tokio-rs/loom |
| **Stars** | ~2.7k |
| **Last push** | 2026-02-20 |
| **Crate** | `loom` (dev-dependency) |

---

## Usage

```rust
#[test]
fn concurrent_sessions() {
    loom::model(|| {
        // spawn loom threads, use loom::sync::Mutex
    });
}
```

Tokio uses loom internally to validate primitives.

---

## vs Miri

| loom | Miri |
|------|------|
| Concurrency **design** bugs | **UB** in `unsafe` |
| `loom::model` tests | `cargo miri test` |
| Safe Rust concurrency | Pointer aliasing |

---

## brainstem relevance

**Only if** `braind` session store uses custom lock-free structures.

Default: `tokio::sync` + `RwLock` — loom not required for v1.

Reach for loom when you write your own `unsafe` concurrent data structure (var store, frame stack).
