# Parser & interpreter patterns — Rust

Synthesis from embedded interpreters, full language implementations, and parser libraries. Written for **BrainScript** (`brain-script` crate) planning — see [design/HANDOVER.md](../design/HANDOVER.md) §4 and the compile pipeline:

```
.bs → AST → Typed AST → BrainIR (JSON) → VM opcodes
```

**Companion doc:** [PATTERNS.md](PATTERNS.md) (CLI/daemon). **Snapshot:** June 2026.

---

## 1. Two buckets

| Bucket | Examples | brain-cli use |
|--------|----------|---------------|
| **Embedded interpreters** | Rhai, Rune, Starlark, CEL | VM design, host function bridge, sandboxing |
| **Parser libraries** | winnow, chumsky, pest, lalrpop | Build `brain-script` lexer/parser |
| **Full language stacks** | Nushell, Boa, Ruff | Pipeline parsing, typecheck, diagnostics at scale |
| **Incremental parsers** | tree-sitter | Future: LSP-style `.bs` editing (not v1) |

---

## 2. Parser technology choice

| Approach | Pros | Cons | Used by |
|----------|------|------|---------|
| **Hand-rolled lexer + recursive descent** | Full control, great errors | More code | Nushell (`nu-parser`), Ruff, Rhai tokenizer |
| **Parser combinators (winnow/chumsky)** | Idiomatic Rust, easy prototyping | Can get slow without care | winnow ecosystem, many new DSLs |
| **PEG (pest)** | Grammar in `.pest` file, readable | Error messages need work | pest grammars repo |
| **LR codegen (lalrpop)** | Powerful grammars, proven | Build step, learning curve | Rust compiler ecosystem |
| **GLR/incremental (tree-sitter)** | Error-tolerant, incremental | JS grammar DSL, not native Rust AST | Helix, Zed |

**Recommendation for BrainScript v1:** **hand-rolled lexer + winnow or chumsky** for expressions/blocks — matches HANDOVER subset scope, keeps errors under your control. Consider lalrpop only if grammar ambiguity becomes painful.

---

## 3. Compile pipeline patterns

| Stage | Common pattern | BrainScript mapping |
|-------|----------------|---------------------|
| **Lex** | Logos or hand `enum Token` | `brain-script::lexer` |
| **Parse** | AST with `Span` on every node | `brain-script::ast` |
| **Name resolution** | Scope stack, symbol table | agent/tool/frame names |
| **Type / privilege check** | Separate pass over AST | **compile-time** tool manifest check (HANDOVER §4.2) |
| **IR** | Lower AST → stable JSON (BrainIR) | testable without VM |
| **VM** | Stack machine or AST walker | `brain-core` interpreter |

**Starlark** and **CEL** emphasize **analysis before execution** — align with `--no-execute` and `brain check`.

---

## 4. Interpreter implementation styles

| Style | Projects | Tradeoff |
|-------|----------|----------|
| **AST walker** | Rhai | Flexible, slower; Rhai admits ~2× Python |
| **Bytecode VM** | Rune, Boa, Lua-style | Faster; more upfront work |
| **AST + optimizer passes** | Rhai optimizer, Rune HIR | Middle ground |
| **Non-Turing-complete** | Starlark, CEL | Safer configs; limits BrainScript unless careful |

BrainScript has **control flow + LLM primitives** — it's Turing-complete in practice. Borrow **sandboxing** ideas from Starlark/CEL (no arbitrary FS in expressions) but not their completeness restrictions.

---

## 5. Host integration (Rust ↔ script)

Universal pattern across Rhai, Rune, Starlark:

1. **Register types/functions** from Rust into script context.
2. **Script calls Rust** for heavy work (tools, LLM, I/O).
3. **Script is control layer** — Rhai book says this explicitly.

```text
BrainScript (.bs)  →  VM opcodes  →  host fns (tools, choose, reasoning)
```

Match the bash harness spike: frames, vars, spill — implement as **host builtins**, not script semantics.

---

## 6. Diagnostics

| Crate | Role |
|-------|------|
| **miette** | Fancy reports, labels, help text, `#[diagnostic]` |
| **ariadne** | Alternative (not surveyed in depth) |
| **codespan** | Used by Gluon, older stacks |

**Rune** ships rich `Diagnostics` + `Source` maps. **Nushell** has `parse_diagnostic`. **Ruff** has battle-tested lexer error recovery.

**Recommendation:** `miette` + span per AST node from day one. Diagnostic codes for privilege failures (`HANDOVER` compile_errors/).

---

## 7. Async & cognition primitives

| Project | Async model |
|---------|-------------|
| **Rune** | First-class async, generators, await in VM |
| **Boa** | Full JS async/await |
| **Rhai** | Sync; host can block |
| **BrainScript** | `choose`, `reasoning`, `escalate` are **host await points** |

Don't build async into the VM for v1 — **pause VM → call Ollama → resume** at host boundary (like Rhai calling async Rust via `sync` bridge, or simpler: single-threaded daemon).

---

## 8. Testing parsers

| Pattern | Example |
|---------|---------|
| **Snapshot tests** | Ruff, Starlark golden tests |
| **Corpus / compile_errors/** | HANDOVER already specifies |
| **insta** | Nushell, many Rust projects |
| **Fuzz** | Rhai fuzz, pest fuzz, cel-rust fuzz |
| **Round-trip** | parse → print → parse |

Ship `brainscript/examples/*.md` (`bs` fenced blocks) as **must-parse** corpus; `compile_errors/` as **must-fail-with-code**.

---

## 9. Workspace layout for `brain-script`

Borrow from surveyed projects:

```text
src/crates/
  brain-script/
    src/
      lexer.rs
      parser/
      ast.rs
      lower.rs      # → BrainIR
      typecheck.rs  # + privileges
      diagnostics.rs
      span.rs
  brain-core/       # VM opcodes, frames (not parser)
```

Optional split later: `brain-ir` crate if IR types grow (Rune has `rune-core`, `hir`).

---

## Recommendations for brain-cli

### v1 parser (Phase 0–1)

1. **Subset grammar** per HANDOVER — don't implement full language.
2. **Lexer + parser in `brain-script`** with `Span` everywhere.
3. **miette** diagnostics; stable error codes.
4. **BrainIR JSON** as contract between compile and VM — test with snapshots.
5. **Privilege pass** as separate visitor (Starlark-style analysis).

### v1 runtime

6. **Stack VM or AST walker** — walker is fine for v1; optimize when profiling says so.
7. **All I/O via host** — tools, LLM, file read for skills.
8. **`--emit-plan` / `--no-execute`** compile-only paths before VM exists.

### Libraries to depend on (likely)

| Crate | Purpose |
|-------|---------|
| `winnow` or `chumsky` | Parser combinators |
| `miette` | Diagnostics |
| `serde` + `serde_json` | BrainIR |
| `thiserror` | `CompileError` enums |

### Read order

1. [cel-rust](repos/cel-rust.md) — small compile+execute loop
2. [rune](repos/rune.md) — VM + diagnostics + book
3. [nushell](repos/nushell.md) — `nu-parser` module split
4. [starlark-rust](repos/starlark-rust.md) — analysis passes
5. [winnow](repos/winnow.md) or [chumsky](repos/chumsky.md) — pick one for expr parsing
6. [miette](repos/miette.md) — error UX

### Defer

- tree-sitter grammar for `.bs` (editor tooling)
- Bytecode optimizer (Rune HIR)
- Full Boa-scale VM
