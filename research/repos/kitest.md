# kitest (`cptpiepmatz/kitest`)

**Why you care:** **Composable test harness toolkit** — when `cargo test`'s built-in harness is too rigid (custom discovery, grouping, suite setup). Building block, not a full framework.

| | |
|---|---|
| **URL** | https://github.com/cptpiepmatz/kitest |
| **Stars** | ~7 |
| **Last push** | 2026-03-04 |
| **License** | MIT |
| **Version** | 0.5.0 |

---

## What it is

Library for building custom test harnesses on top of `cargo test`:

- Replace filtering, execution strategy, formatting independently
- Supports `harness = false` + custom `main`
- Grouped tests with shared setup/teardown
- Data-driven tests (tests not from Rust source)

**Pronounced "kai-test".**

---

## Structure

Single main crate + examples:

```
kitest/           # Library
examples/         # default, group_by, macros
doc/crate/        # Documentation crate
```

Minimal dependencies: `crossbeam-channel`.

---

## Usage pattern

```toml
[[test]]
name = "integration"
harness = false
```

```rust
fn main() {
    kitest::harness()
        // customize strategies
        .run();
}
```

---

## Related projects

| Crate | Focus |
|-------|-------|
| **skuld** | Runtime preconditions, fixture injection, `inventory` registration |
| **rustest** | pytest-like fixtures, parametrized tests |
| **rtest** | Resource-based integration testing with external deps |

kitest is the **lowest-level** of these — foundation for building higher-level styles.

---

## Lessons for brainstem

### Probably skip for v1

brainstem doesn't need a custom test harness initially — **nextest + standard `#[test]`** is enough.

### Consider later if

- You want **data-driven BrainScript conformance tests** (`.bs` files as test cases with custom runner)
- You need **grouped integration tests** sharing one `braind` instance with custom lifecycle

---

## brainstem mapping

| kitest | brainstem |
|--------|-----------|
| Custom test discovery | Future: run `.bs` conformance corpus |
| Grouped harness | Future: VM opcode tests in batches |
| Standard tests + nextest | v1 approach |

Read kitest when BrainScript has a **large `.bs` test corpus** that shouldn't be one-file-per-test Rust boilerplate.
