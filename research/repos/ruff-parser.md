# Ruff Python parser (`astral-sh/ruff`)

**Why you care:** State-of-the-art **fast hand-written lexer + parser** in Rust — error recovery, snapshot tests, modular `parser/` subtree. Model for production-grade parsing engineering.

| | |
|---|---|
| **URL** | https://github.com/astral-sh/ruff |
| **Stars** | ~48k |
| **Last push** | 2026-06-24 |
| **Focus crate** | `crates/ruff_python_parser` |
| **License** | MIT |

---

## Architecture (parser only)

Ruff is a full Python linter, but the parser stack is cleanly isolated:

```
crates/
  ruff_python_parser/
    src/
      lexer.rs
      lexer/
      parser/
      token_source.rs
      typing.rs
      semantic_errors.rs
      snapshots/      # insta snapshot tests
  ruff_python_ast/   # AST types (separate crate)
```

**Hand-written recursive descent** — no code generation. Optimized for speed (parses millions of lines in CI).

---

## Engineering practices

| Practice | Detail |
|----------|--------|
| **Snapshot tests** | `insta` for parse output |
| **Lexer tests** | Separate from parser tests |
| **Semantic errors** | Post-parse validation pass |
| **TokenSet** | Bitset for lookahead |
| **Error recovery** | Continue parsing after errors (linter needs partial AST) |

---

## Lessons for BrainScript

### Take

1. **Separate `lexer`, `parser`, `ast` crates** at scale — for v1, modules in one crate are fine.
2. **`snapshots/`** — copy for BrainScript parse tests.
3. **`semantic_errors.rs`** — privilege errors separate from syntax errors.
4. **Hand-rolled lexer** when you control the grammar — no generator required for success.

### Skip

- Ruff's performance tricks (memchr, etc.) until profiling demands.

---

## brainstem mapping

| Ruff | BrainScript |
|------|-------------|
| `ruff_python_parser` | `brain-script` structure target |
| `ruff_python_ast` | `ast.rs` or `brain-ir` types |
| `semantic_errors` | privilege pass |
| `snapshots/` | `tests/snapshots/parse/` |

Not an interpreter — **parser engineering reference only**. Pair with [cel-rust](cel-rust.md) for execute loop.
