# pest (`pest-parser/pest`)

**Why you care:** Most popular **PEG parser generator** for Rust — grammar lives in `.pest` files, generates parser code. Good when grammar is stable and readable.

| | |
|---|---|
| **URL** | https://github.com/pest-parser/pest |
| **Stars** | ~5.4k |
| **Last push** | 2026-06-23 |
| **License** | MIT OR Apache-2.0 |

---

## Architecture

Workspace:

| Crate | Role |
|-------|------|
| `pest` | Runtime PEG engine |
| `pest_derive` | `#[derive(Parser)]` macro |
| `meta` | Grammar → codegen |
| `generator` | Build tooling |
| `vm` | Matcher VM |
| `grammars/` | Example grammars |
| `debugger` | Grammar debugger |

**Usage pattern:**

```rust
#[derive(Parser)]
#[grammar = "brainscript.pest"]
struct BrainScriptParser;
```

Then map pairs → AST manually (`pest` doesn't build AST for you).

---

## Tradeoffs

| Pros | Cons |
|------|------|
| Grammar is documentation | Error messages need custom work |
| Handles ambiguity via PEG priority | Left recursion tricks needed |
| `pest_derive` is ergonomic | Less flexible than combinators mid-refactor |

---

## Lessons for BrainScript

### Consider if

- BrainScript grammar stabilizes and you want a **single `.pest` spec**.
- You prefer grammar-first over code-first.

### Skip if

- Rapid grammar churn in v1 — combinators (winnow) iterate faster.
- You need world-class errors — miette + hand parser may win.

---

## brainstem mapping

| pest | BrainScript |
|------|-------------|
| `brainscript.pest` | formal grammar doc |
| `pest_derive` | generated parser |
| Manual pair → AST | `ast.rs` builders |
| `grammars/` examples | reference for testing pest |

Many Rust DSLs use pest; BrainScript's agent syntax may be easier with recursive descent + winnow.
