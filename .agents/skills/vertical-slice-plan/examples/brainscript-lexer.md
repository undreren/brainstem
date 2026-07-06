---
name: BrainScript lexer (v1 subset)
overview: Lexer for the BrainScript v1 subset — token stream, spans, and miette diagnostics as the first language vertical slice.
todos:
  - id: 01-lexer-crate
    content: brain-script crate skeleton and token types
    status: pending
  - id: 02-lexer-impl
    content: Lexer implementation with span tracking
    status: pending
  - id: 03-diagnostics
    content: miette diagnostics and golden error tests
    status: pending
isProject: false
---

# BrainScript lexer (v1 subset)

## Parents
- #TBD — BrainScript lexer: token stream and span diagnostics

## What we're building

A lexer for the BrainScript v1 subset (tools, agents, skills, `when`, `call`, `run`) that produces a token stream with source spans. Compile errors surface through miette-style diagnostics so `brain check` and tests can assert on `E0xx` codes.

**Out of scope for this slice**

- Parser / AST / IR lowering.
- Privilege checking or agent manifest resolution.
- braind gRPC wiring.
- Ollama or runtime execution.
- Full language surface (cognition primitives, `with` blocks).

---

## BrainScript

### Behavior

- Tokenize keywords, identifiers, strings, punctuation for the v1 subset.
- Every token carries `(start_line, start_col, end_line, end_col)`.
- Invalid input produces structured diagnostics (unexpected char, unclosed string).
- Corpus fixtures under `src/tests/fixtures/brainscript/` for must-parse / must-fail.

---

## Runtime

**No planned changes** — lexer is library-only in this slice.

---

## braind

**No planned changes.**

---

## CLI

**No planned changes** — `brain check` integration is a follow-up slice.

---

## Proto

**No planned changes.**

---

## Integrations

**No planned changes.**

---

## Sub-issue manifest

### ST-1. BrainScript: crate skeleton and token types
**Parent:** #TBD · **Area:** brainscript · **Blocks:** (none)
**Goal:** `brain-script` crate exists with public `Token`, `TokenKind`, and `Span` types.
**Includes:** crate in workspace (or bootstrap extension), token enum, span struct, unit tests for token construction.
**Excludes:** lexer logic, parser, diagnostics.
**Verify:**
- [ ] `cd src && cargo test -p brain-script` passes
- [ ] `TokenKind` covers v1 subset keywords from HANDOVER.md

---

### ST-2. BrainScript: lexer implementation
**Parent:** #TBD · **Area:** brainscript · **Blocks:** ST-1
**Goal:** `lex(source: &str) -> Result<Vec<Token>, LexError>` for the v1 subset.
**Includes:** lexer module, string/comment handling, fixture-driven tests.
**Excludes:** parser, miette integration, CLI.
**Verify:**
- [ ] `WeekendAgent.md` fenced blocks tokenize without error
- [ ] Malformed input returns `LexError` with span

---

### ST-3. Testkit: lexer diagnostics and golden errors
**Parent:** #TBD · **Area:** testkit · **Blocks:** ST-2
**Goal:** miette diagnostics and golden compile-error fixtures for lexer failures.
**Includes:** miette dependency, `compile_errors/` fixtures, insta or json golden snapshots.
**Excludes:** parser errors, privilege errors.
**Verify:**
- [ ] `cargo test` includes golden lexer error tests
- [ ] Diagnostic output includes line/column and error code
