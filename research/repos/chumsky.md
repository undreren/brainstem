# Chumsky (`zesterer/chumsky`)

**Why you care:** **Parser combinator** library focused on great error recovery and Pratt parsing — strong alternative to winnow for expression-heavy DSLs.

| | |
|---|---|
| **URL** | https://github.com/zesterer/chumsky (mirrored; primary dev on Codeberg) |
| **Stars** | ~4.5k |
| **Last push** | 2026-03-27 |
| **License** | MIT |

---

## What it is

Single library crate for building parsers:

- Recursive descent + Pratt parsing
- **Error recovery** — collect multiple errors per parse
- Generic over input type (`&str` or custom token stream)

```rust
let parser = text::ident()
    .map(|s: &str| s.to_string())
    .padded();
```

---

## Tradeoffs

| Pros | Cons |
|------|------|
| Excellent error messages | Heavier than winnow |
| Good for full language parsers | Repo moved to Codeberg (check upstream) |
| Active community | Learning curve |

---

## Lessons for BrainScript

### Consider if

- You want **multiple diagnostics per file** in `brain check`.
- Expression parsing dominates development time.

### vs winnow

Try both on a **BrainScript expression subset** — pick whichever reads better for agent/block syntax.

---

## brainstem mapping

| Chumsky | BrainScript |
|---------|-------------|
| Pratt parser | `choose`/`with` expressions |
| Error recovery | `brain check` listing all errors |
| Token input | lexer → `chumsky::Stream` |

Pair with **miette** for pretty output.
