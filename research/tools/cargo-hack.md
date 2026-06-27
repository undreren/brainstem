# cargo-hack (`taiki-e/cargo-hack`)

**What it is:** Runs **cargo commands across feature flag combinations** — catch `#[cfg(feature)]` breakages.

| | |
|---|---|
| **URL** | https://github.com/taiki-e/cargo-hack |
| **Stars** | ~840 |
| **Last push** | 2026-06-03 |
| **Install** | `cargo binstall cargo-hack` |

---

## Usage

```bash
cargo hack check --each-feature
cargo hack test --each-feature --no-dev-deps
cargo hack build --feature-powerset --exclude-features big
```

---

## When to use

- Library crates with optional features (`sync`, `daemon`, `mcp`)
- Workspace where `default-features = false` matters

---

## brainstem relevance

When `brain-core` grows feature flags (e.g. `ollama`, `icm-index`), run in CI:

```bash
cargo hack check --workspace --each-feature
```

Low priority until features exist — but standard in serious library CI.
