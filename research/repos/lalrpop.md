# Lalrpop (`lalrpop/lalrpop`)

**Why you care:** **LR(1) parser generator** used across the Rust ecosystem — powerful for complex grammars, generates Rust parser code at build time.

| | |
|---|---|
| **URL** | https://github.com/lalrpop/lalrpop |
| **Stars** | ~3.5k |
| **Last push** | 2026-06-22 |
| **License** | MIT OR Apache-2.0 |

---

## Architecture

```
lalrpop/          # Main crate (parser generator)
lalrpop-util/     # Runtime support (ParseError, etc.)
doc/              # Book
```

**Usage:** `.lalrpop` grammar files → `build.rs` runs `lalrpop` → generated `grammar.rs`.

```lalrpop
expr: i32 = {
    <l:@expr> "+" <r:@expr> => l + r,
    <n:i32> => n,
};
```

---

## Tradeoffs

| Pros | Cons |
|------|------|
| Handles complex grammars | Build-time codegen step |
| Proven (Rust compiler tooling) | Learning curve vs combinators |
| Good for expression precedence | Error recovery is manual |

---

## Lessons for BrainScript

### Consider if

- Expression precedence and ambiguous grammar become painful with hand parsing.
- You want generated parser with clear grammar file.

### Skip if

- v1 subset is small — winnow/chumsky faster to bootstrap.
- You dislike `build.rs` complexity in CI.

---

## brain-cli mapping

| Lalrpop | BrainScript |
|---------|-------------|
| `.lalrpop` grammar | optional formal spec |
| `lalrpop-util::ParseError` | integrate with miette |
| Used by Rust compiler | precedent for serious languages |

**Middle ground:** use lalrpop for **expression** sub-grammar only; hand-parse agent declarations.
