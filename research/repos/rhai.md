# Rhai (`rhaiscript/rhai`)

**Why you care:** Most popular **embedded scripting engine** for Rust — AST evaluation, tight host integration, `#![no_std]` option. The Rhai book explicitly says: *use Rhai as a thin dynamic layer over Rust code.*

| | |
|---|---|
| **URL** | https://github.com/rhaiscript/rhai |
| **Stars** | ~5.5k |
| **Last push** | 2026-05-31 |
| **Crate** | `rhai` 1.25.1 |
| **License** | MIT OR Apache-2.0 |

---

## Architecture

Single main crate (+ `codegen` proc-macros for `#[rhai_fn]`):

```
src/
  tokenizer.rs    # Lexer
  parser.rs       # → AST
  ast/            # AST nodes
  engine.rs       # Eval engine (AST walker)
  eval/           # Expression evaluation
  optimizer.rs    # AST optimization passes
  types/          # Dynamic Value type
  packages/       # Standard library modules
  module/         # Module resolution
```

**No bytecode VM** — walks AST. Deliberately ~2× slower than Python for typical workloads; trades speed for embeddability.

---

## Key dependencies

`smallvec`, `thin-vec`, `ahash`, `smartstring` — memory-conscious dynamic values. Optional `serde`, `rust_decimal`, `no_std`.

---

## Host integration pattern

```rust
// Register Rust fn → script calls it
engine.register_fn("fetch", |url: &str| -> String { ... });
```

`Scope` passes variables/constants into scripts. **All heavy work in Rust** — script is control flow only.

---

## Lessons for BrainScript

### Take

- Dynamic `Value` type vs BrainScript typed AST — you want **static** privilege checks; don't copy Rhai's fully dynamic model.
- `optimizer.rs` — optional AST pass before run.
- `internals` feature for testing AST shape.
- Fuzz target in repo.

### Skip

- Fully dynamic typing for v1 BrainScript.
- Rhai's goal of maximal embed flexibility — you own the language spec.

---

## brain-cli mapping

| Rhai | BrainScript |
|------|-------------|
| `register_fn` | host builtins: `choose`, `reasoning`, tools |
| AST walker | Phase 1: acceptable; BrainIR + VM later |
| `Scope` | var store / frame stack in `brain-core` |
| Script = control | `.bs` orchestrates; Rust executes |

**Book:** https://rhai.rs/book — read "Rust integration" chapter.
