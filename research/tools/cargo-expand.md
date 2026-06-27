# cargo-expand (`dtolnay/cargo-expand`)

**What it is:** Pretty-prints the **expanded output of `macro_rules!` and `derive` macros** — indispensable for debugging proc macros.

| | |
|---|---|
| **URL** | https://github.com/dtolnay/cargo-expand |
| **Stars** | ~3.1k |
| **Last push** | 2026-06-24 |
| **Install** | `cargo binstall cargo-expand` |

---

## Usage

```bash
cargo expand brain_script::parser
cargo expand --test parse_expr
```

Shows what `#[derive(...)]`, `tonic::include_proto!`, `clap::Parser` actually expand to.

---

## brain-cli relevance

When you add:

- `prost`/`tonic` generated code debugging
- Custom `#[brain_tool]` proc macros later
- Complex `clap` subcommands

**dtolnay ecosystem** — same author as `syn`, `quote`, `anyhow` — battle-tested.

Not CI — local debug only.
