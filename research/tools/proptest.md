# proptest (`proptest-rs/proptest`)

**What it is:** **Property-based testing** — generate thousands of random inputs, shrink failures to minimal reproducers.

| | |
|---|---|
| **URL** | https://github.com/proptest-rs/proptest |
| **Crate** | `proptest` (dev-dependency) |
| **Stars** | ~2.2k |
| **Last push** | 2026-05-27 |

---

## Usage

```rust
use proptest::prelude::*;

proptest! {
    #[test]
    fn roundtrip_parse(input in "\\PC*") {
        let ast = parse(&input)?;
        let printed = to_string(&ast);
        prop_assert_eq!(parse(&printed)?, ast);
    }
}
```

Failed cases saved under `proptest-regressions/` for CI replay.

---

## vs insta / unit tests

| proptest | insta |
|----------|-------|
| Finds edge cases you didn't imagine | Locks known good output |
| Shrinking | Review workflow |
| Parser invariants | CLI/diagnostic output |

Use **both** on `brain-script`.

---

## brainstem relevance

Properties worth testing:

- parse(serialize(ast)) ≡ ast (for valid programs)
- privilege checker monotonic: adding deny never allows more
- BrainIR lowering preserves tool references

Not installed — `dev-dependency` in `brain-script`.
