# CEL (Common Expression Language)

**Why you care:** Minimal, **non-Turing-complete** expression language with a normative spec and protobuf AST — the reference design for inline guards (`if tool.requires_privilege("shell")`), policy checks, and `brain expr` subsets.

| | |
|---|---|
| **Language definition** | [cel-spec/doc/langdef.md](https://github.com/google/cel-spec/blob/master/doc/langdef.md) |
| **Intro** | [cel-spec/doc/intro.md](https://github.com/google/cel-spec/blob/master/doc/intro.md) |
| **Protobuf AST** | [cel-spec/proto/cel/expr](https://github.com/google/cel-spec/tree/master/proto/cel/expr) |
| **Repo** | https://github.com/google/cel-spec (maintained with [cel-expr/cel-spec](https://github.com/cel-expr/cel-spec)) |
| **Rust impl** | [cel-rust/cel-rust](https://github.com/cel-rust/cel-rust) — see [repos/cel-rust.md](../repos/cel-rust.md) |
| **Primary use** | Kubernetes admission, IAM conditions, Firebase Security Rules |

---

## How the spec is written

| Layer | Approach |
|-------|----------|
| **Structure** | `intro.md` (tutorial) + `langdef.md` (normative reference) |
| **Grammar** | Explicit `grammar` fenced blocks for expr + separate lexis section |
| **Precedence** | Numbered table (1–8) tied directly to grammar productions |
| **Semantics** | Per-operator sections: typing rules, evaluation, errors |
| **Interop** | Canonical protobuf messages for AST + checked expressions (wire-stable) |
| **Typing** | **Gradual typing** — static where possible; `dyn` / `Struct` deferred to runtime |
| **Conformance** | Minimum nesting/repetition limits spelled out for implementations |

CEL separates **text → AST → checked expr → eval** with optional binary serialization between compile and run — ideal for control-plane vs data-plane split.

---

## Language design

| Design choice | Rationale |
|---------------|-----------|
| Expression-only (no statements) | Safe to embed in APIs and policy engines |
| Proto message types as context | `account.user_id`, `has()`, `size()` over known schemas |
| Bounded execution | No unbounded loops; macros expand at compile time |
| Overloaded builtins (`size`) | Ergonomic for dynamic JSON-like data |
| `has()` for presence | Field existence without null dereference |
| Host functions | Applications extend the function registry |

---

## Examples

### Boolean guards on proto-shaped data

```cel
has(account.user_id) || has(account.gaia_id)
size(account.emails) > 0
account.display_name.startsWith("team-")
matches(account.phone_number, "^[0-9-]+$")
```

### Construction and indexing

```cel
Account{user_id: "ada"}.user_id == "ada"
[true, false, true][1] == false
{"blue": 0x000080, "red": 0xFF0000}["red"] == 0xFF0000
```

### Gradual typing with dynamic structs

```cel
has(account.properties.id) && size(account.properties.id) > 0

type(account.properties.id) == string || type(account.properties.id) == list
```

### Macros and comprehensions

```cel
// List comprehension (macro-expanded)
[account.emails.filter(e, e.endsWith("@example.com"))]

// Map filter
account.emails.filter(e, e.contains("@"))
```

### Ternary and short-circuit

```cel
size(account.emails) > 0 ? account.emails[0] : "none"

// && and || short-circuit like C/Java
```

---

## Lessons for BrainScript

| CEL | BrainScript |
|-----|-------------|
| `langdef.md` + `intro.md` split | `brainscript/spec.md` + tutorial examples |
| Grammar + precedence table | Single source of truth for parser tests |
| Protobuf AST | Consider stable IR serialization for cached compiles |
| `Program::compile` / `execute` | `brain check` vs `brain run` phase split |
| Gradual typing | Tool args typed when known; `dyn` for plugin boundaries |
| Non-Turing-complete core | Privilege expressions should not loop forever |

**Read next:** [repos/cel-rust.md](../repos/cel-rust.md) for the smallest Rust compile loop in this research set.
