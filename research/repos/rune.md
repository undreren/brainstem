# Rune (`rune-rs/rune`)

**Why you care:** Modern **embeddable language with bytecode VM**, async, hot reload, excellent diagnostics — closest to a "real" language implementation you can study without parsing all of rustc.

| | |
|---|---|
| **URL** | https://github.com/rune-rs/rune |
| **Stars** | ~2.3k |
| **Last push** | 2026-06-23 |
| **License** | MIT OR Apache-2.0 |

---

## Architecture

Workspace crates:

| Crate | Role |
|-------|------|
| `rune` | Main: parse, compile, VM |
| `rune-core` | Core types |
| `rune-cli` | `rune run`, `--dump`, `--trace` |
| `rune-modules` | Rust ↔ Rune stdlib (JSON, etc.) |
| `rune-macros` | Derive macros |
| `rune-languageserver` | LSP |
| `rune-wasm` | WASM target |

Inside `crates/rune/src/`:

```
parse/          # Parser
grammar/        # Grammar definitions
ast/            # AST
hir/            # High-level IR (lowering)
compile/        # → bytecode
runtime/        # Stack VM execution
diagnostics/    # Error reporting
source.rs       # Source map
span.rs         # Spans
Vm              # Entry point for execution
```

**Pipeline:** source → parse → compile → **stack-based VM**.

---

## Highlights

- `rune::prepare(&mut sources).build_vm()` — compile API.
- `--dump --trace` CLI for debugging bytecode.
- Async/await, generators, pattern matching in language.
- Reference-counted memory (no GC pauses).
- **Book** (mdBook) documents VM stack, hot reload, multithreading.

---

## Key dependencies

Custom runtime; `termcolor` for diagnostics; modular `rune-modules` for Rust interop.

---

## Lessons for BrainScript

### Take

1. **Separate `parse/`, `hir/`, `runtime/`** — even if v1 skips HIR, reserve the seam.
2. **`Sources` + `Diagnostics` + span** — copy the API shape for `brain compile`.
3. **`prepare().build_vm()`** — analogous to `compile(.bs) → BrainIR → Vm`.
4. CLI `--trace` for debugging agent plans.

### Defer

- Full async VM — host handles `reasoning` awaits.
- Hot reload — nice for skill dev later.

---

## brainstem mapping

| Rune | BrainScript |
|------|-------------|
| `hir/` | BrainIR lowering |
| `runtime/` | `brain-core` VM |
| `rune-modules` | tool + Ollama host fns |
| `diagnostics/` | `miette` + `brain check` |
| `rune-cli --dump` | `brain compile --out bir.json` |

**Book:** https://rune-rs.github.io/book/
