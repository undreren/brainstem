# winnow (`winnow-rs/winnow`)

**Why you care:** Modern **parser combinator** crate (nom successor) — actively maintained, good error support, fits BrainScript bootstrap.

| | |
|---|---|
| **URL** | https://github.com/winnow-rs/winnow |
| **Stars** | ~920 |
| **Last push** | 2026-06-16 |
| **License** | MIT |

---

## What it is

Library (single crate), not a language. Combinators for parsing bytes/str:

```rust
use winnow::prelude::*;

fn parse_digits(input: &mut &str) -> ModalResult<u32> {
    digit1.parse_to(..).parse_next(input)
}
```

Successor to `nom` with better error types and `ModalResult`.

---

## Features

- `Stream` trait for `&str`, `&[u8]`, etc.
- `Separated`, `Repeat`, `Alt`, `Delimited` combinators
- Integration with `miette` via community patterns
- Used by many CLIs and config parsers in 2025–2026

---

## Tradeoffs vs chumsky

| winnow | chumsky |
|--------|---------|
| Bottom-up combinator style | Pratt parsing, error recovery built-in |
| Lighter | More opinionated |
| Great for lexeme-level parsing | Great for expression-heavy langs |

---

## Lessons for BrainScript

### Take

1. **Top pick for v1 parser** alongside hand-written lexer.
2. Parse `&str` with spans via `Located` or custom input type.
3. Combine with `miette` for labeled errors.

### Pattern

```text
lexer (enum Token) → winnow parser on token slice
     OR
winnow directly on source with span tracking
```

---

## brainstem mapping

| winnow | BrainScript |
|--------|-------------|
| Combinators | `brain-script::parser::expr` |
| `ModalResult` | compile error propagation |
| Examples in repo | copy patterns for `parse_block` |

**Recommendation:** default choice for BrainScript expression/block parsing unless you prefer chumsky's error recovery.
