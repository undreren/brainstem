# Starlark

**Why you care:** Canonical example of an **embedded configuration DSL** — familiar syntax, deliberately restricted semantics, host-defined builtins. Closest cultural match to BrainScript as a language living inside `braind`.

| | |
|---|---|
| **Spec** | [bazelbuild/starlark/spec.md](https://github.com/bazelbuild/starlark/blob/master/spec.md) |
| **Repo** | https://github.com/bazelbuild/starlark (~3k stars) |
| **Implementations** | [starlark-go](https://github.com/google/starlark-go), [facebook/starlark-rust](https://github.com/facebook/starlark-rust) |
| **Primary use** | Bazel build files (`BUILD.bazel`), buck2, custom embedders |

---

## How the spec is written

| Layer | Approach |
|-------|----------|
| **Structure** | Single long Markdown doc: overview → lexical → types → expressions → statements → builtins → **grammar reference** at end |
| **Notation** | Prose definitions with inline `code` examples; formal grammar deferred to appendix |
| **Precedence** | Described in prose per operator section, then consolidated in grammar reference |
| **Semantics** | Operational — each construct explained with evaluation rules and edge cases |
| **Host boundary** | Explicit: core spec vs embedder-provided functions/types (Bazel rules, etc.) |
| **Evolution** | Design docs + mailing list; spec is source of truth for cross-implementation compatibility |

The spec explicitly states it was derived from the Go implementation and influenced by Python and Go language specs — a practical “document what exists, normative for all ports” style.

Key spec principles called out upfront:

- Deterministic, hermetic execution
- No I/O, no network, no recursion (by default)
- Data structures become immutable via **freezing**
- Syntax is a **strict subset of Python**

---

## Language design

| Design choice | Rationale |
|---------------|-----------|
| Python-like syntax | Lowers authoring cost for target audience |
| No user-defined types | Keeps embedder in control of the object model |
| `load()` for modules | Explicit dependency graph between `.star` files |
| Bounded loops only | Config must terminate; parallel-safe evaluation |
| First-class functions | DRY for repeated structural patterns |
| Frozen values after module eval | Safe concurrent reads from host |

---

## Examples

### BUILD-style configuration

```python
cc_library(
    name = "greeting",
    srcs = ["greeting.cc"],
    hdrs = ["greeting.h"],
    deps = [":common"],
)

cc_test(
    name = "greeting_test",
    srcs = ["greeting_test.cc"],
    deps = [":greeting"],
)
```

`cc_library` / `cc_test` are **host builtins**, not Starlark keywords.

### Functions, comprehensions, freezing

```python
def greet(name):
    return "hello, " + name

names = ["ada", "linus", "grace"]
greetings = [greet(n) for n in names]

def double(x):
    return x * 2

# After module completes, top-level bindings are frozen.
```

### Module loading

```python
load("//tools:macros.star", "k8s_deployment", "k8s_service")

k8s_deployment(
    name = "api",
    image = ":api_image",
    replicas = 3,
)
```

### Intentionally forbidden (vs Python)

```python
# No classes, exceptions, import, global, while True, or unbounded recursion.
# No open(), no threading, no reflection.
```

---

## Lessons for BrainScript

| Starlark | BrainScript |
|----------|-------------|
| Host builtins (`cc_library`) | Tool/skill/agent constructors registered by `braind` |
| `load()` graph | `import` / module graph for `.bs` libraries |
| Freezing + determinism | Privilege pass + reproducible agent plans |
| Separate syntax crate | `brain-script` parse-only vs `brain-core` eval |
| Grammar appendix | Start prose-first; add formal grammar when lexer stabilizes |

**Read next:** [repos/starlark-rust.md](../repos/starlark-rust.md) for Rust implementation layout.
