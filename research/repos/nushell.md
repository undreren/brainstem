# Nushell (`nushell/nushell`)

**Why you care:** Best open-source example of a **Rust DSL with pipelines, gradual typing, and a dedicated parser crate** — `nu-parser` is worth studying module-by-module.

| | |
|---|---|
| **URL** | https://github.com/nushell/nushell |
| **Stars** | ~40k |
| **Last push** | 2026-06-24 |
| **Version** | 0.113.2 |
| **License** | MIT |

---

## Architecture (parser-relevant)

```
crates/
  nu-parser/        # Lex + parse + typecheck  ← study this
  nu-engine/        # Evaluation
  nu-protocol/      # Values, types, AST defs
  nu-command/       # Built-in commands
  nu-cli/           # REPL
  nu-lang/          # Language keywords / shapes
```

`nu-parser/src/` (modular recursive descent):

| Module | Role |
|--------|------|
| `lex.rs` | Lexer |
| `parser.rs` | Main parse entry |
| `parse_expressions.rs` | Expressions |
| `parse_keywords.rs` | Keywords |
| `parse_pipeline.rs` | Pipelines (`\|`) |
| `parse_block.rs` | Blocks |
| `type_check.rs` | Type checking |
| `flatten.rs` | AST transforms |
| `exportable.rs` | Module exports |

---

## Parse pipeline

Source → lex → parse (with **lite_parser** for signatures) → type_check → engine.

Nushell has **shapes** (syntax patterns) and **block schemas** — similar spirit to BrainScript agent manifests.

---

## Key dependencies

Large workspace: `serde`, `miette`-style diagnostics, custom `nu-protocol` value system.

---

## Lessons for BrainScript

### Take

1. **One file per syntactic construct** — `parse_*.rs` scales better than monolithic parser.
2. **`nu-protocol` separates AST/Value from parser** — BrainIR as shared types crate.
3. **`type_check.rs` as distinct pass** — privilege check is another pass on same AST.
4. **Pipeline syntax** — BrainScript may have `with` chains; study pipeline parsing.
5. **AGENTS.md** at repo root for contributors.

### Skip for v1

- Full `$env` value system — overkill.
- Plugin protocol (`nu-plugin-*`).

---

## brainstem mapping

| Nushell | BrainScript |
|---------|-------------|
| `nu-parser` | `brain-script` |
| `nu-protocol` | AST + BrainIR types |
| `nu-engine` | `brain-core` VM |
| `type_check.rs` | privilege + type pass |
| `parse_keywords.rs` | `choose`, `reasoning`, `escalate`, `with` |

Nushell is **not embedded** — it's a shell — but the parser engineering is top-tier.
