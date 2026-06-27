# tree-sitter (`tree-sitter/tree-sitter`)

**Why you care:** **Incremental, error-tolerant parsing** for editors — powers Helix, Zed, Neovim. Not for v1 BrainScript VM, but the right tool if `.bs` gets IDE support.

| | |
|---|---|
| **URL** | https://github.com/tree-sitter/tree-sitter |
| **Stars** | ~26k |
| **Last push** | 2026-06-22 |
| **License** | MIT |

---

## What it is

C library + Rust bindings. Grammars written in **JavaScript** (`grammar.js`), compiled to C, produces **concrete syntax tree**.

**Properties:**

- Incremental re-parse on edits (fast for IDE)
- Parses **broken** code (error nodes)
- Not a semantic analyzer — you walk CST yourself

---

## Architecture

```
tree-sitter/        # C core
lib/binding_rust/   # Rust crate `tree-sitter`
cli/                # tree-sitter CLI for grammar dev
```

Downstream: `tree-sitter-rust`, `tree-sitter-python`, etc. as separate grammar repos.

---

## vs BrainScript compiler parser

| tree-sitter | brain-script parser |
|-------------|---------------------|
| Concrete syntax tree | Abstract syntax tree |
| Error tolerant | Must reject invalid for `brain check` |
| IDE highlighting | Compilation |
| JS grammar DSL | Rust parser code |

**Use both:** tree-sitter for editor; `brain-script` for semantics — same as Rust uses tree-sitter in editors + rustc for compile.

---

## Lessons for BrainScript

### Defer to Phase 2+

- `tree-sitter-brainscript` grammar for Helix/Cursor extension.
- Don't block v1 on tree-sitter.

### Take

- Incremental parse is why editors feel snappy — not relevant to `braind` batch compile.

---

## brainstem mapping

| tree-sitter | BrainScript |
|-------------|-------------|
| `grammar.js` | future `.bs` syntax spec |
| CST → highlight | IDE only |
| `brain-script` | semantic compile path |

Reference when BrainScript gets a **language server** — see also `starlark_lsp`, `rune-languageserver`.
