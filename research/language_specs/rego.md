# Rego (Open Policy Agent)

**Why you care:** Declarative **policy over JSON-shaped documents** — rules that define virtual documents, queries that ask “what holds?”. Strong pattern for BrainScript privilege rules and “what is allowed given this session + tool call?”

| | |
|---|---|
| **Policy language reference** | [openpolicyagent.org/docs/policy-language](https://www.openpolicyagent.org/docs/latest/policy-language/) |
| **Rego reference (formal)** | [openpolicyagent.org/docs/policy-reference](https://www.openpolicyagent.org/docs/latest/policy-reference/) |
| **Repo** | https://github.com/open-policy-agent/opa (~10k stars) |
| **Playground** | https://play.openpolicyagent.org/ |
| **Primary use** | K8s admission, microservice authz, CI policy, Terraform plan checks |

---

## How the spec is written

| Layer | Approach |
|-------|----------|
| **Structure** | Web docs as normative reference (not a single `spec.md` in-repo) |
| **Notation** | Examples-first; rules introduced as `name := value` then generalized |
| **Semantics** | Datalog heritage — rules define relations; evaluation = query answering |
| **Evolution** | `rego.v1` import for stable keywords; `future.keywords` for migration |
| **Data model** | JSON values + `input` / `data` document hierarchies |
| **Builtins** | Large categorized builtin reference (strings, collections, crypto, etc.) |

Rego is unusual: the **language reference lives in OPA docs**, while the engine is open source. Treat the docs site as the spec; version-pin when citing behavior.

---

## Language design

| Design choice | Rationale |
|---------------|-----------|
| Declarative rules | Author states *what* should hold, not execution order |
| `package` modules | Namespacing for reusable policy libraries |
| `import rego.v1` | Explicit language version / keyword set |
| Partial definitions | Rules can be incremental (`allow` from multiple files) |
| `some` / `every` quantifiers | Express existence and universal conditions |
| `with` overrides | Test policies by overriding `input` or `data` inline |

---

## Examples

### Complete rules (scalars and objects)

```rego
package example

import rego.v1

pi := 3.14159

rect := {"width": 2, "height": 4}
```

### Conditional allow (imperative style spelled declaratively)

```rego
package authz

import rego.v1

default allow := false

allow if {
    input.method == "GET"
    input.path == "/health"
}

allow if {
    input.method == "POST"
    input.role == "admin"
}
```

### Iteration and comprehensions

```rego
package teams

import rego.v1

deny[msg] if {
    some label in input.metadata.labels
    not startswith(label, "team-")
    msg := sprintf("invalid label: %v", [label])
}
```

### `some` and set rules

```rego
package k8s

import rego.v1

violation contains msg if {
    some container in input.spec.containers
    container.securityContext.privileged == true
    msg := sprintf("privileged container: %v", [container.name])
}
```

### Testing with `with`

```rego
test_allow_admin if {
    allow with input as {"method": "POST", "role": "admin"}
}
```

---

## Lessons for BrainScript

| Rego | BrainScript |
|------|-------------|
| Rules over `input` document | Policy over `{ session, tool, args }` JSON |
| `default deny` | Safe default for tool execution |
| `contains` / set rules | Collect all privilege violations, not just first |
| `with` for tests | Fixture-driven policy tests in `brain check` |
| Docs-as-spec | Acceptable for v1 if versioned; formal grammar later |
| Datalog query model | Good for “enumerate forbidden calls”, harder for procedural agents |

**Contrast:** Rego is query-centric, not a host-embedding DSL. BrainScript needs procedural steps; use Rego patterns for **authorization layer**, not the main language.

**Pair with:** [cel.md](cel.md) — CEL for inline per-field expressions; Rego for package-level policy modules.
