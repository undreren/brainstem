# insta (`mitsuhiko/insta`)

**What it is:** **Snapshot testing** — assert output matches a checked-in reference file; review diffs with `cargo insta review`.

| | |
|---|---|
| **URL** | https://github.com/mitsuhiko/insta |
| **Stars** | ~2.9k |
| **Last push** | 2026-06-11 |
| **Install** | crate + `cargo binstall cargo-insta` |

---

## Usage

```rust
insta::assert_json_snapshot!(brain_ir);
insta::assert_snapshot!(diagnostics);
```

```bash
cargo insta review    # accept/reject changes interactively
cargo insta test --review  # CI mode
```

Supports JSON, YAML, RON, redactions, glob snapshots.

---

## Where it's standard

- Parser AST dumps
- Compiler diagnostics (stable output)
- CLI `--emit-plan` golden output
- Ruff, many Rust compilers use this pattern

---

## brain-cli relevance

**Primary test tool** for:

- `brain compile` → BrainIR JSON snapshots
- `brain check` error output (with redactions for paths)
- Parse corpus in `brainscript/examples/`

Pair with [miette](../repos/miette.md) — snapshot the rendered diagnostic text.
