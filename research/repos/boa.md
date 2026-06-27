# Boa (`boa-dev/boa`)

**Why you care:** Full **lexer → parser → AST → bytecode VM → GC** pipeline for a real language (JavaScript). Study when you outgrow a simple AST walker.

| | |
|---|---|
| **URL** | https://github.com/boa-dev/boa |
| **Stars** | ~7.3k |
| **Last push** | 2026-06-20 |
| **License** | MIT OR Unlicense |
| **Edition** | Rust 2024 |

---

## Architecture

Workspace under `core/`:

| Crate | Role |
|-------|------|
| `boa_parser` | Lexer + parser → AST |
| `boa_ast` | AST node definitions |
| `boa_engine` | VM, execution, builtins |
| `boa_gc` | Garbage collector |
| `boa_interner` | String interning |
| `boa_runtime` | Runtime hooks |
| `cli` | REPL / runner |

**Pipeline:** Source → **parser** → AST → **compiler** → bytecode → **VM** (with GC).

---

## Parser (`boa_parser`)

Separate lexer with token types; parser produces `boa_ast` with span info. Full ECMAScript grammar — overkill to read entirely, but module boundaries are the lesson.

---

## Key dependencies

`regress` (regex engine), `icu` crates, `hashbrown`, optional `jemalloc`/`mimalloc`.

Strict workspace lints; heavy CI (WPT tests).

---

## Lessons for BrainScript

### Take

1. **`ast` crate independent of `engine`** — BrainIR types separate from VM.
2. **String interner** — consider for identifier/skill names if profiling matters.
3. **GC** — BrainScript probably uses Rust-owned session state, not JS-style GC. Simpler.

### Defer

- Full VM + GC — months of work. Not v1.

---

## brainstem mapping

| Boa | BrainScript |
|-----|-------------|
| `boa_parser` | `brain-script` lexer/parser |
| `boa_ast` | AST |
| `boa_engine` | `brain-core` VM (simplified) |
| Bytecode | BrainIR opcodes (optional phase) |

Use Boa as a **roadmap** for where a bytecode VM leads, not as code to copy.
