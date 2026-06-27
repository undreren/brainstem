# HCL (HashiCorp Configuration Language)

**Why you care:** HCL is a **meta-framework for configuration DSLs** — not one language but a pattern for splitting **structure**, **expressions**, and **templates** with a syntax-agnostic information model. Useful if BrainScript grows block-oriented config (agents, tools, policies) with embedded expressions.

| | |
|---|---|
| **Info model spec** | [hashicorp/hcl/spec.md](https://github.com/hashicorp/hcl/blob/main/spec.md) |
| **Native syntax spec** | [hashicorp/hcl/hclsyntax/spec.md](https://github.com/hashicorp/hcl/blob/main/hclsyntax/spec.md) |
| **JSON syntax spec** | [hashicorp/hcl/json/spec.md](https://github.com/hashicorp/hcl/blob/main/json/spec.md) |
| **Repo** | https://github.com/hashicorp/hcl |
| **Primary use** | Terraform, Vault, Consul, Nomad, Packer |

---

## How the spec is written

HCL uses a **two-tier specification**:

### Tier 1 — Syntax-agnostic information model (`spec.md`)

Defines abstract types independent of surface syntax:

- `Body`, `Block`, `Attribute`
- Expression AST (when syntax supports it)
- **Language-agnostic type system** (`string`, `number`, `bool`, `list`, `map`, `null`, dynamic)
- Mapping rules: each concrete syntax must lower to this model

### Tier 2 — Concrete syntax (`hclsyntax/spec.md`, `json/spec.md`)

Defines lexing, parsing, and lowering to the info model. Native syntax is further split into three **integrated sub-languages**:

| Sub-language | Role |
|--------------|------|
| **Structural** | Blocks, attributes, bodies — top-level config shape |
| **Expression** | Literals, operators, functions, `for` expressions |
| **Template** | String interpolation `${…}` and directives `%{…}` |

### Notation conventions

- Semi-formal EBNF-like rules with explicit caveat: **prose wins over grammar on conflict**
- Global productions = `Uppercase`, local = `lowercase`
- `|`, `*`, `?` for alternation/repetition/option
- Unicode and comment rules specified precisely (UTF-8, no BOM, UAX #31 identifiers)

---

## Language design

| Design choice | Rationale |
|---------------|-----------|
| Multiple syntaxes, one model | Terraform accepts `.tf` and `.tf.json`; tools share eval logic |
| Blocks with labels | Repeated structured sections (`resource "aws_s3_bucket" "logs"`) |
| Expression sub-language reusable alone | REPLs, debuggers, limited embed contexts |
| Template as expression variant | Human-authored strings with interpolation |
| Dynamic type + null | Config often partial or computed at apply time |

---

## Examples

### Structural + expressions (Terraform-style)

```hcl
variable "region" {
  type    = string
  default = "eu-west-1"
}

resource "aws_s3_bucket" "logs" {
  bucket = "brainstem-logs-${var.region}"

  tags = {
    project = "brainstem"
    env     = "dev"
  }
}

output "bucket_name" {
  value = aws_s3_bucket.logs.bucket
}
```

### Template interpolation

```hcl
locals {
  greeting = "Hello, ${var.user}!"
  directive = "%{ if var.debug ~}verbose%{ endif ~}"
}
```

### Expression-only (sub-language in isolation)

```hcl
# Valid as an expression value:
[
  for k, v in var.services : {
    name = k
    port = v.port
  }
  if v.enabled
]
```

### JSON profile (same information model)

```json
{
  "variable": {
    "region": {
      "default": "eu-west-1"
    }
  }
}
```

---

## Lessons for BrainScript

| HCL | BrainScript |
|-----|-------------|
| Info model vs syntax | `BrainIR` / AST independent of `.bs` surface syntax |
| Block + attribute shape | `agent`, `tool`, `skill` as labeled blocks |
| Three sub-languages | Markdown body (structural) + inline `expr` + string templates |
| Prose-over-grammar rule | Document edge cases in spec prose, not only PEG |
| Multiple syntax targets | Future: `.bs` and JSON/YAML import to same IR |

**Contrast:** HCL optimizes for **infrastructure config**, not general scripting — expressions are rich but modules are host-defined (providers), similar in spirit to Starlark builtins.
