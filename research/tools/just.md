# just (`casey/just`)

**What it is:** **`justfile` command runner** — like Make, but designed for recipes, nicer syntax, cross-platform.

| | |
|---|---|
| **URL** | https://github.com/casey/just |
| **Stars** | ~34k |
| **Last push** | 2026-06-24 |
| **Install** | `cargo binstall just` or brew |

---

## Example

```just
set shell := ["bash", "-cu"]

default:
    just check

check:
    cargo check --workspace

test:
    cargo nextest run

deny:
    cargo deny check
```

```bash
just test
just --list
```

---

## vs Makefile / cargo aliases

| just | cargo alias |
|------|-------------|
| Multi-step, env, comments | Single cargo invocation |
| Works outside cargo tree | `.cargo/config.toml` only |
| ICM-friendly (`just` in repo root) | Hidden |

---

## brain-cli relevance

Put `justfile` at repo root or `src/`:

- `just check` — workspace
- `just braind` — run daemon dev
- `just examples` — parse all `.bs` examples

**Highest-star tool in this folder** — universal Rust project glue.
