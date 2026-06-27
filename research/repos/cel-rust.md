# cel-rust (`cel-rust/cel-rust`)

**Why you care:** Small, focused **parse → compile → execute** loop for a **sandboxed expression language** — good minimum viable compiler architecture.

| | |
|---|---|
| **URL** | https://github.com/cel-rust/cel-rust |
| **Stars** | ~640 |
| **Last push** | 2026-06-24 |
| **Crate** | `cel` 0.13.0 |
| **License** | MIT |

---

## What it does

Implements Google's [CEL](https://github.com/google/cel-spec) — non-Turing-complete expressions for policy/config (Kubernetes, IAM-style rules).

---

## Architecture

```
cel/
  src/
    parser/       # CEL grammar
    context.rs    # Variable + function bindings
    functions.rs  # Builtins
    lib.rs        # Program::compile(), execute()
```

**API:**

```rust
let program = Program::compile("1 + 2 == 3")?;
let result = program.execute(&context)?;
```

**Two-phase:** compile (parse + validate) then execute with `Context`.

Custom functions registered on context — same host pattern as Rhai.

---

## Key dependencies

Minimal — ANTLR mentioned in language stats for grammar tooling; runtime is pure Rust.

Includes `fuzz/` and `example/` crates.

---

## Lessons for BrainScript

### Take

1. **`Program::compile` vs `execute`** — maps to `brain compile` vs `brain run`.
2. **Context holds host functions** — tool registry at execute time.
3. **Small enough to read in an afternoon** — start here before Rune/Boa.
4. **Non-Turing-complete** discipline — useful for future `brain expr` subset, not full `.bs`.

### Different

- CEL has no blocks/agents/skills — expression-only.

---

## brain-cli mapping

| CEL | BrainScript |
|-----|-------------|
| `Program::compile` | `brain check` / `brain compile` |
| `Context` | session + tool registry in `braind` |
| `parser/` | smallest reference for parser module layout |
| Policy expressions | future: inline guards on tool calls |

**Read this repo first** if you want a compact compiler to grok in one sitting.
