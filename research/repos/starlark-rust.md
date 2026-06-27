# Starlark Rust (`facebook/starlark-rust`)

**Why you care:** Production **analysis-first** interpreter — separate syntax crate, compile-time checks, deterministic execution. Good model for **privilege / capability checking** before run.

| | |
|---|---|
| **URL** | https://github.com/facebook/starlark-rust |
| **Stars** | ~990 |
| **Last push** | 2026-06-19 |
| **License** | Apache-2.0 |

---

## Architecture

```
starlark_syntax/     # Lexer, parser, AST, diagnostics (no eval)
starlark/            # Evaluator, values, builtins
starlark_derive/     # Proc macros for Rust↔Starlark
starlark_lsp/        # LSP server
starlark_bin/        # CLI
gazebo/              # Internal utility crates
allocative/          # Memory profiling hooks
```

**Key split:** `starlark_syntax` has **zero evaluation** — parse and analyze without running. This is the pattern for `brain check` / privilege pass.

`starlark_syntax/src/`:

- `lexer.rs`, `syntax.rs` — tokenize + parse
- `diagnostic.rs`, `codemap.rs` — errors with spans
- `dialect.rs` — language variants

---

## Language properties

- Python-like syntax, **deterministic** (no threads, no I/O in pure Starlark).
- **Not Turing-complete** in theory — loops bounded in practice for Bazel configs.
- Rich **type hints** and compile-time errors in newer dialects.

---

## Key dependencies

`derive_more`, `inventory` (plugin registration), `tokio` (LSP/bin), `thiserror`, custom `gazebo` utils.

---

## Lessons for BrainScript

### Take

1. **`syntax` crate separate from `eval`** — `brain-script` vs `brain-core` boundary.
2. **Dialect** concept — BrainScript version/evolution without breaking old `.bs`.
3. **Analysis passes** before eval — map directly to privilege checker.
4. **LSP crate** — future `brain` editor support pattern.
5. Golden tests in `lexer_tests/`.

### Different

- Starlark forbids many things BrainScript needs (LLM calls, tools). Use analysis pattern, not restriction model.

---

## brainstem mapping

| Starlark | BrainScript |
|----------|-------------|
| `starlark_syntax` | `brain-script` (parse + typecheck + privileges) |
| `starlark` eval | `brain-core` VM |
| `dialect.rs` | BrainScript language version |
| Determinism | Only for pure `.bs` subsets; tools are side effects |
