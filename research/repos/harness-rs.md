# harness-rs (`liliang-cn/harness-rs`)

**Why you care:** Most directly comparable **coding-agent harness** in Rust — modular crates, agent loop, sandbox, MCP, optional daemon. Published on crates.io as `harness-rs-*`.

| | |
|---|---|
| **URL** | https://github.com/liliang-cn/harness-rs |
| **Last push** | 2026-05-18 |
| **License** | MIT OR Apache-2.0 |
| **Version** | 0.0.14 |

---

## What it does

Framework for building autonomous coding agents. Philosophy: **Agent = Model + Harness**. Implements harness engineering ideas (Böckeler / Lopopolo) — memory, blueprints, permissions, skills, sensors.

---

## Crate map (27+ crates)

| Crate | Role |
|-------|------|
| `harness-core` | Core types, agent loop primitives |
| `harness-loop` | Main agent loop |
| `harness-context` | Context assembly |
| `harness-blueprint` | Deterministic + agent state machine |
| `harness-permissions` | Security gates |
| `harness-sandbox` | Execution sandbox |
| `harness-skills` | Skill loading |
| `harness-tools-*` | fs, shell, web, tasks, memory, skills |
| `harness-models` | LLM adapters |
| `harness-mcp` / `harness-mcp-client` | MCP server/client |
| `harness-hooks` | Observability hooks |
| `harness-compactor` | Context compaction |
| `harness-daemon` | Optional background daemon |
| `harness-scheduler` | Scheduled jobs |
| `harness-cli` | `harness` binary |
| `harness-recall-sqlite` | SQLite memory |
| `harness-sensors-*` | Repo sensors (rust) |

Meta-crate `harness` re-exports for ergonomic use.

---

## Key dependencies

tokio, async-trait, thiserror, anyhow, clap, reqwest, serde, schemars (typical agent stack).

---

## CLI surface

- `harness skills list/export`
- `harness new` — scaffold agent
- `harness trace` — run observability

Supports `--memory`, `--record`, `HARNESS_*` env vars in examples.

---

## Architecture ideas

1. **Blueprint** — mix deterministic steps + LLM steps with retry/fallback. brain-cli has BrainScript control flow instead.
2. **Open `Memory` trait** — `FileMemory` JSONL + `MemorySynthesizer` (cheap model distillation).
3. **Permissions on tool patches** — e.g. gate `RunCommand`.
4. **Optional daemon** — not required for all deployments.

---

## Lessons for brain-cli

### Take

- Fine-grained crate split for **tools**, **models**, **permissions** — but only when each crate has a clear boundary.
- `trace` subcommand for debugging agent runs.
- MCP as separate crates.

### Differentiate

- BrainScript replaces blueprint YAML + markdown skills.
- gRPC daemon is core to brain-cli, optional here.
- harness-rs targets coding agents; brain-cli targets BrainScript + ICM.

---

## brain-cli mapping

Use harness-rs as a **checklist of harness concerns** to implement over time:

| harness-rs | brain-cli phase |
|------------|-----------------|
| `harness-loop` | BrainScript VM loop |
| `harness-permissions` | compile-time privilege checks |
| `harness-tools-fs/shell` | tool runtime |
| `harness-models` | Ollama provider |
| `harness-daemon` | `braind` |
| `harness-mcp` | post-v1 |
