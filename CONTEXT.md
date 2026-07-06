# brainstem

ICM project for **BrainScript** and the local agent harness — CLI (`brain`), daemon (`braind`), design, language examples, and implementation planning. **All Rust code** lives under [`src/`](src/CONTEXT.md); the repo root is not a code tree.

**Scope (revamp):** language and runtime only — parser, IR, compile checks, session/VM, `braind`, and `brain` CLI. ICM navigation, research, and infra live here for reference but are not primary delivery targets unless an issue explicitly includes them.

**Agent workflow:** backlog capture → refine → vertical slice plan → beast master / beast mode. Skills live under `.agents/skills/`; GitHub automation in [docs/github-automation.md](docs/github-automation.md) (`BRAINSTEM_GITHUB_MCP_TOKEN`).

**Start here:** [design/HANDOVER.md](design/HANDOVER.md)

## Folder structure

```text
.
├── AGENTS.md
├── CONTEXT.md
├── README.md
├── architecture/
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
| [docs/github-automation.md](docs/github-automation.md) | GitHub MCP + `gh` fallback for cloud agents. |
| [skills-lock.json](skills-lock.json) | Agent skill provenance (adapted from mac-studio-setup). |

## Areas

| Title | Path | Role |
|-------|------|------|
| Architecture | [architecture/](architecture/CONTEXT.md) | Proposed `src/` layout, dependencies, C4 model, testing methodology. |
| Design | [design/](design/CONTEXT.md) | Handover, architecture decisions, planning. |
| BrainScript | [brainscript/](brainscript/CONTEXT.md) | `.bs` examples and reference programs. |
| Research | [research/](research/CONTEXT.md) | Comparative study of Rust CLI/daemon and harness projects. |
| Src | [src/](src/CONTEXT.md) | Rust crates, protobuf, tests — all code artifacts. |

Indexes here must match disk; assistants update this file when the root tree or **Areas** change.
