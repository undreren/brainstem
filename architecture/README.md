# Architecture index

Implementation blueprint for **brain-cli** — derived from comparative research and [design/HANDOVER.md](../design/HANDOVER.md).

**Snapshot:** June 2026.

---

## Reading order

| # | Document | When to read |
|---|----------|--------------|
| 1 | [SRC-LAYOUT.md](SRC-LAYOUT.md) | Bootstrapping the workspace or adding a crate |
| 2 | [PATTERNS.md](PATTERNS.md) | Deciding where a feature belongs |
| 3 | [DEPENDENCIES.md](DEPENDENCIES.md) | Adding a crate dependency or CI tool |
| 4 | [C4.md](C4.md) | Onboarding, reviews, external communication |
| 5 | [TESTING.md](TESTING.md) | Writing tests or setting up CI |

---

## Research inputs

| Source | Contribution |
|--------|--------------|
| [research/PATTERNS.md](../research/PATTERNS.md) | Daemon + CLI workspace, tonic, SQLite, nextest |
| [research/PARSER-PATTERNS.md](../research/PARSER-PATTERNS.md) | `brain-script` pipeline, miette, winnow |
| [research/MEMORY-PATTERNS.md](../research/MEMORY-PATTERNS.md) | `brain-core::memory`, sqlite-vec roadmap |
| [research/tools/TOOL-PATTERNS.md](../research/tools/TOOL-PATTERNS.md) | Dev/CI tool stack |
| [repos/atuin.md](../research/repos/atuin.md) | gRPC daemon + thin CLI analog |
| [repos/crabtalk.md](../research/repos/crabtalk.md) | Layer boundary contracts |
| [repos/harness-rs.md](../research/repos/harness-rs.md) | Harness concern checklist |
| `icm-agent/dev/testing.md` | Use-case tree, golden fixtures, WireMock LLM |

---

## Relationship to HANDOVER

| HANDOVER | Architecture |
|----------|--------------|
| Product semantics (BrainScript, modes, RPC names) | Unchanged — spec of record |
| High-level crate list (§3.2) | Expanded in [SRC-LAYOUT.md](SRC-LAYOUT.md) with modules |
| Testing pyramid (§10) | Formalized in [TESTING.md](TESTING.md) with fixture layout |

Update **both** when architectural decisions change.
