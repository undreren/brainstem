# cargo-fuzz (`rust-fuzz/cargo-fuzz`)

**What it is:** Scaffolding for **libFuzzer** fuzz targets in Rust projects.

| | |
|---|---|
| **URL** | https://github.com/rust-fuzz/cargo-fuzz |
| **Stars** | ~1.8k |
| **Last push** | 2026-06-09 |
| **Install** | `cargo install cargo-fuzz` (nightly toolchain) |

---

## Usage

```bash
cargo fuzz init
cargo fuzz add parse_brainscript
cargo fuzz run parse_brainscript
```

Generates `fuzz/` workspace with harness calling your parser with random bytes.

---

## When to use

- Parser, decoder, protobuf wire format
- Any code that must not panic on bad input

**OSS-Fuzz** integration path for published security-sensitive projects.

---

## brainstem relevance

High value for **`brain-script` lexer/parser**:

```rust
// fuzz/fuzz_targets/parse.rs
fuzz_target!(|data: &[u8]| {
    let _ = brain_script::parse_fuzz_input(data);
});
```

Must not panic; return `Err` on garbage. Complements [proptest](proptest.md) structured cases.
