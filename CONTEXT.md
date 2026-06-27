# brainstem

ICM project for **BrainScript** and the local agent harness — CLI (`brain`), daemon (`braind`), design, language examples, and implementation planning. **All Rust code** lives under [`src/`](src/CONTEXT.md); the repo root is not a code tree. GitHub delivery rituals (issues → PR) live under [`delivery/`](delivery/CONTEXT.md).

**Start here:** [design/HANDOVER.md](design/HANDOVER.md)

## Folder structure

```text
.
├── AGENTS.md
├── CONTEXT.md
├── README.md
├── architecture/
├── delivery/
├── design/
├── research/
├── brainscript/
└── src/
```

## Contents

| Path | Description |
|------|-------------|
| [AGENTS.md](AGENTS.md) | ICM traversal contract for assistants. |
| [README.md](README.md) | Project overview and build pointer. |
| [design/HANDOVER.md](design/HANDOVER.md) | Canonical architecture, CLI spec, proto overview, roadmap. |
| [research/README.md](research/README.md) | Research index — reading order for all comparative studies. |

## Areas

| Title | Path | Role |
|-------|------|------|
| Architecture | [architecture/](architecture/CONTEXT.md) | Proposed `src/` layout, dependencies, C4 model, testing methodology. |
| Delivery | [delivery/](delivery/CONTEXT.md) | GitHub issue → PR playbooks (beast-mode, beast-master). |
| Design | [design/](design/CONTEXT.md) | Handover, architecture decisions, planning. |
| BrainScript | [brainscript/](brainscript/CONTEXT.md) | `.bs` examples and reference programs. |
| Research | [research/](research/CONTEXT.md) | Comparative study of Rust CLI/daemon and harness projects. |
| Src | [src/](src/CONTEXT.md) | Rust crates, protobuf, tests — all code artifacts. |

Indexes here must match disk; assistants update this file when the root tree or **Areas** change.
