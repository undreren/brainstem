# CUE

**Why you care:** CUE treats **types, values, and constraints as one lattice** — strong fit for validating agent configs, tool schemas, and partial plans where multiple sources merge. Spec is a model example of Go-style EBNF + formal semantics.

| | |
|---|---|
| **Spec** | [cue-lang/cue/doc/ref/spec.md](https://github.com/cue-lang/cue/blob/master/doc/ref/spec.md) |
| **Repo** | https://github.com/cue-lang/cue (~4k stars) |
| **Primary use** | Kubernetes validation, config unification, schema + data in one file |

---

## How the spec is written

| Layer | Approach |
|-------|----------|
| **Structure** | Go-spec clone: notation → lexis → grammar → types/values → expressions → builtins |
| **Notation** | Full EBNF meta-grammar (same as Go spec), then CUE productions in CamelCase |
| **Semantics** | **Lattice theory** — values ordered by subsumption (`⊑`); unification (`&`) = greatest lower bound |
| **Examples** | Inline throughout; commas elided in examples per automatic comma insertion rules |
| **Implementation notes** | Explicit restrictions (NUL disallowed, BOM handling) |

The spec openly lists influences: Go, JSON, Jsonnet, HCL, Prolog, BCL/GCL — useful bibliography for DSL design.

---

## Language design

| Design choice | Rationale |
|---------------|-----------|
| No types vs values distinction | `string` is both type and value; ` "hi" ⊑ string` |
| Unification (`&`) | Merge configs from multiple files; conflicts → bottom (`_|_`) |
| Optional fields, defaults | `port: *8080 \| int` — default with constraint |
| Definitions (`#Name`) | Reusable schemas embedded in language |
| JSON superset | Import JSON; export JSON after evaluation |
| Commas optional | Line breaks insert commas (like Go) |

---

## Examples

### Schemas and constraints

```cue
#Port: int & >=1024 & <=65535

server: {
    host: string
    port: #Port
}

server: {
    host: "localhost"
    port: 8080
}
```

### Unification across files

```cue
// base.cue
service: {
    name: "braind"
    replicas: 1
}

// overlay.cue
service: {
    replicas: 3
    env: "prod"
}

// Evaluated: { name: "braind", replicas: 3, env: "prod" }
```

### Defaults and disjunctions

```cue
#LogLevel: "debug" | "info" | "warn" | "error"

logging: {
    level: *"info" | #LogLevel
    format: "json" | *"text"
}
```

### List comprehensions and filters

```cue
tools: ["read_file", "run_shell", "search"]

privileged: [for t in tools if t != "run_shell" { t }]
// → ["read_file", "search"]
```

### Bottom on conflict

```cue
a: { x: 1 }
b: { x: "one" }
merged: a & b   // _|_ — incompatible types for x
```

---

## Lessons for BrainScript

| CUE | BrainScript |
|-----|-------------|
| Lattice / unification | Merge tool policies from defaults + user overrides |
| `#Schema` definitions | Shared `Agent`, `Tool`, `Privilege` schemas in `.bs` |
| Bottom as error | `brain check` reports conflict as structured diagnostic |
| EBNF spec style | Good template if BrainScript publishes a formal grammar |
| Constraint-first | Validate plans before `brain run`, not only at runtime |

**Contrast:** CUE is not a general scripting language — no arbitrary host calls in the core. BrainScript needs imperative agent steps; borrow CUE for **static validation**, not execution model.
