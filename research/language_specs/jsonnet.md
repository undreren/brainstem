# Jsonnet

**Why you care:** **Functional configuration** with inheritance (`+`), lazy evaluation, and JSON output — the reference for composing generated config from fragments. Spec uses formal methods (type rules + big-step semantics).

| | |
|---|---|
| **Spec** | [jsonnet.org/ref/spec.html](https://jsonnet.org/ref/spec.html) |
| **Tutorial** | [jsonnet.org/learning/tutorial.html](https://jsonnet.org/learning/tutorial.html) |
| **Repo** | https://github.com/google/jsonnet (~7k stars) |
| **Primary use** | Kubernetes manifests (ksonnet, Tanka), Grafana dashboards, multi-env config |

---

## How the spec is written

| Layer | Approach |
|-------|----------|
| **Audience** | Spec is for implementers; users read tutorial + language reference |
| **Lexing** | Informal token classes (`id`, `number`, `string`, `operator`) |
| **Syntax** | BNF-style tables (`expr ∈ Expr ::= …`) |
| **Static semantics** | Type rules (`Γ ⊢ e : T`) for rejection before run |
| **Dynamic semantics** | Big-step operational rules (`e ⇓ v`) |
| **Precision** | Explicit about edge cases — spec exists for compatible reimplementations |

Jsonnet is one of the few config DSLs with **full operational semantics** published, not just grammar + prose.

---

## Language design

| Design choice | Rationale |
|---------------|-----------|
| JSON output only | Interop with every downstream tool |
| Lazy objects | Fields evaluated only when needed |
| `+` object merge | Layer base + environment overlays |
| `local` bindings | DRY without mutable state |
| `import` / `importstr` | Code vs raw file inclusion |
| `assert` | Config-time validation with messages |
| Hidden fields (`::`) | Implementation details omitted from JSON export |
| Pure functions | No host callbacks in core language |

---

## Examples

### Objects and locals

```jsonnet
{
  local greeting = "Hello",
  name: "brainstem",
  message: greeting + ", " + self.name + "!",
}
```

### Inheritance (object extension)

```jsonnet
local base = {
  apiVersion: "v1",
  kind: "Deployment",
  metadata: { labels: { app: "braind" } },
};

base + {
  metadata+: { name: "braind-prod" },
  spec: {
    replicas: 3,
    template: {
      spec: { containers: [{ name: "braind", image: "braind:1.0" }] },
    },
  },
}
```

### Functions and comprehensions

```jsonnet
local mkPort(name, port) = { name: name, containerPort: port };

{
  ports: [
    mkPort("grpc", 50051)
    for mkPort("http", 8080)
    if true
  ],
}
```

### Assert and error

```jsonnet
{
  assert self.replicas > 0 : "replicas must be positive",
  replicas: 2,
}
```

```jsonnet
error "unreachable environment: " + std.extVar("env")
```

### Import

```jsonnet
local lib = import "lib.libsonnet";

lib.baseService("braind") + { replicas: 5 }
```

---

## Lessons for BrainScript

| Jsonnet | BrainScript |
|---------|-------------|
| `+` / `+:` merge | Compose agent defaults + user overrides |
| `assert` in language | Inline `brain check` constraints with messages |
| Hidden fields | Internal IR fields not shown in exported plans |
| Operational semantics | Worth publishing for BrainScript if multiple impls expected |
| JSON-only output | BrainScript may emit BrainIR/JSON plans for `braind` |
| Pure core | Keep side effects in host; language describes structure |

**Contrast:** Jsonnet has no long-running agents or tool calls — it's data generation. Best for **artifact templates** (generated k8s, CI matrices), not the agent loop itself.

**Pair with:** [cue.md](cue.md) — Jsonnet for generation, CUE for validation of merged output.
