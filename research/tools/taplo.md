# taplo (`tamasfe/taplo`)

**What it is:** **TOML toolkit** — formatter, validator, LSP for `Cargo.toml`, `deny.toml`, config files.

| | |
|---|---|
| **URL** | https://github.com/tamasfe/taplo |
| **Stars** | ~2.3k |
| **Last push** | 2026-03-11 |
| **Install** | `cargo binstall taplo-cli` |

---

## Usage

```bash
taplo fmt
taplo check
taplo lint
```

Editor extension provides TOML LSP (schema validation for Cargo).

---

## brain-cli relevance

Workspace will have multiple `Cargo.toml`, `.config/nextest.toml`, `deny.toml`, maybe `bacon.toml`.

**taplo fmt** in pre-commit or CI keeps manifests consistent.

Less exciting than Miri; high daily utility for multi-crate repos.
