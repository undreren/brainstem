# Architecture

Proposed **brainstem** implementation architecture — workspace layout under [`src/`](../src/CONTEXT.md), crate boundaries, dependencies, C4 model, and formal testing methodology. Synthesized from [design/HANDOVER.md](../design/HANDOVER.md), [research/](../research/CONTEXT.md), and ICM harness testing conventions (June 2026).

**Rules:** Treat documents here as the implementation blueprint. When crate boundaries or test layers change, update these files in the same task. Canonical product spec remains `design/HANDOVER.md`; this area is the **how to build it** view.

## Folder structure

```text
architecture/
├── CONTEXT.md
├── README.md
├── SRC-LAYOUT.md
├── DEPENDENCIES.md
├── PATTERNS.md
├── C4.md
└── TESTING.md
```

## Contents

| Path | Description |
|------|-------------|
| [README.md](README.md) | Reading order and document map. |
| [SRC-LAYOUT.md](SRC-LAYOUT.md) | Proposed `src/` workspace tree — crates, bins, modules, tests. |
| [DEPENDENCIES.md](DEPENDENCIES.md) | Runtime, build, and dev-tool dependencies with rationale. |
| [PATTERNS.md](PATTERNS.md) | Architectural patterns, abstractions, and layer contracts. |
| [C4.md](C4.md) | C4 model — context, containers, components, key code elements. |
| [TESTING.md](TESTING.md) | Concrete, implementable testing methodology (use-case tree, goldens, mocks). |
