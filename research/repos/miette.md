# miette (`zkat/miette`)

**Why you care:** **Diagnostic reporting** for Rust CLI tools — labeled spans, help text, fancy terminal output. Use with `brain check` from day one.

| | |
|---|---|
| **URL** | https://github.com/zkat/miette |
| **Stars** | ~2.6k |
| **Last push** | 2026-06-01 |
| **Crate** | `miette` |
| **License** | Apache-2.0 |

---

## What it is

Not a parser — a **diagnostic renderer** and error derive macro:

```rust
#[derive(Debug, Diagnostic, Error)]
#[error("privilege denied: tool `{tool}` not in manifest")]
#[diagnostic(code(brain::privilege::denied))]
struct PrivilegeError {
    #[label("called here")]
    span: SourceSpan,
    tool: String,
}
```

Supports:

- `Report` wrapping multiple diagnostics
- `NamedSource` for file contents + name
- JSON output mode (CI)
- `#[help]` and `#[related]` annotations

---

## Integration pattern

1. Parser attaches `SourceSpan` (byte offsets) to AST nodes.
2. Typecheck/privilege pass returns `miette::Report`.
3. CLI prints via `miette::fancy::FancyTheme` or JSON.

Used by/near: many modern Rust CLIs; pairs with winnow/chumsky.

---

## Lessons for BrainScript

### Take

1. **Stable diagnostic codes** — `brain::parse::expected_agent`, `brain::privilege::denied` (HANDOVER `compile_errors/`).
2. **`NamedSource::new("agent.bs", source)`** in `brain compile`.
3. JSON diagnostics for CI / Cursor integration.

### Don't

- Use miette *instead of* structured `CompileError` enums — wrap them.

---

## brainstem mapping

| miette | BrainScript |
|--------|-------------|
| `Diagnostic` derive | all compile errors |
| `SourceSpan` | lexer/parser spans |
| `Report` | `brain check` output |
| JSON mode | CI test `compile_errors/` |

**Dependency:** add `miette` to `brain-script` and `brainstem` early.
