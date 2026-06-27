# Language specs

Comparative notes on **domain-specific languages with formal specifications** — how each spec is written, how the language is designed, and what BrainScript can borrow. Companion to [PARSER-PATTERNS.md](../PARSER-PATTERNS.md) and parser/interpreter repo notes under [repos/](../repos/).

Snapshot: **June 2026**.

## Folder structure

```text
language_specs/
├── CONTEXT.md
├── starlark.md
├── hcl.md
├── cue.md
├── cel.md
├── rego.md
└── jsonnet.md
```

## Contents

| Path | Summary |
|------|---------|
| [starlark.md](starlark.md) | Embedded Python-like config DSL (Bazel). Prose-first spec, grammar appendix, host extension model. |
| [hcl.md](hcl.md) | HashiCorp configuration framework. Layered spec: syntax-agnostic model + native syntax sub-languages. |
| [cue.md](cue.md) | Constraint-based data language. Go-style EBNF spec, lattice semantics, types-as-values. |
| [cel.md](cel.md) | Sandboxed expression language (K8s, IAM). Grammar + operator tables, protobuf AST, gradual typing. |
| [rego.md](rego.md) | Declarative policy language (OPA). Rule/query model inspired by Datalog; docs-as-spec. |
| [jsonnet.md](jsonnet.md) | Functional JSON extension. Operational semantics + type rules; object-oriented config. |

## Reading order

1. **CEL** — smallest surface; closest to a future `brain expr` guard subset.
2. **Starlark** — embedded DSL + host builtins; maps to BrainScript privileges and `braind` embedding.
3. **HCL** — if BrainScript needs structural blocks + expression sub-language split.
4. **CUE** — constraint/unification model for validation-heavy configs.
5. **Rego** — declarative rules over JSON-shaped data; policy-as-data patterns.
6. **Jsonnet** — inheritance and composition for generated config artifacts.
