# OpenFang (`RightNow-AI/openfang`)

**Why you care:** Highest-profile **Rust agent OS** — kernel/runtime/api split, single ~32MB binary, MCP, WASM sandbox. Aspirational scale; also a warning about scope.

| | |
|---|---|
| **URL** | https://github.com/RightNow-AI/openfang |
| **Stars** | ~18k |
| **Last push** | 2026-05-14 (active through May 2026) |
| **License** | Apache-2.0 OR MIT |
| **Version** | 0.6.9 |

---

## What it does

"Agent Operating System" — autonomous **Hands** (scheduled agents), 53 tools, 40 channel adapters, dashboard, MCP server mode, migration from OpenClaw/LangChain. Ships as one binary with bundled skills and hands compiled in.

---

## Process model

```
openfang CLI ──► openfang kernel (in-process daemon)
                      │
                      ├── openfang-runtime (agent loop, LLM drivers)
                      ├── openfang-api (REST/WS/SSE + dashboard)
                      ├── openfang-memory (SQLite + vectors)
                      └── openfang-channels (Telegram, Discord, …)
```

`openfang start` runs the daemon; dashboard at `localhost:4200`. CLI also has TUI and MCP server mode.

---

## Crate map (14 crates)

| Crate | Role |
|-------|------|
| `openfang-kernel` | Orchestration, RBAC, scheduler, budgets |
| `openfang-runtime` | Agent loop, LLM drivers, tools, WASM, MCP |
| `openfang-api` | 140+ HTTP endpoints, OpenAI-compatible API |
| `openfang-memory` | SQLite, embeddings, compaction |
| `openfang-types` | Core types, taint tracking, signing |
| `openfang-cli` | CLI + daemon management + TUI |
| `openfang-hands` | Autonomous capability packages |
| `openfang-skills` | SKILL.md parser, bundled skills |
| `openfang-channels` | Messaging adapters |
| `openfang-extensions` | MCP templates, credential vault |
| `openfang-wire` | P2P protocol |
| `openfang-desktop` | Tauri tray app |
| `openfang-migrate` | Import from other frameworks |
| `xtask` | Build automation |

---

## Key dependencies

| Area | Crates |
|------|--------|
| Async | tokio |
| HTTP | axum 0.8, tower, tower-http |
| DB | rusqlite bundled |
| WASM | wasmtime 43 |
| MCP | rmcp 1.2 |
| CLI | clap, ratatui, colored |
| Crypto | ed25519-dalek, aes-gcm, argon2 |
| Email/MQTT | lettre, rumqttc (integrations) |

Release profile: `lto = true`, `codegen-units = 1`, strip.

---

## Notable design choices

1. **Kernel enforces capability gates** — agents declare required tools; RBAC at orchestration layer. Good model for BrainScript privilege checks.
2. **Hands as compiled manifests** — `HAND.toml` + prompts bundled in binary. brainstem equivalent: compiled-in default skills + user `.bs` on disk.
3. **Single binary distribution** — workspace compiles to one artifact; internal crates aren't user-facing.
4. **Pre-1.0 velocity** — they ship fast, break minors; pin commits for prod.

---

## Lessons for brainstem

### Take

- Named split: **kernel** (orchestration) vs **runtime** (agent loop) vs **api** (wire surface).
- `doctor`, `init`, `start` CLI vocabulary.
- WASM sandbox behind tool trait (later).
- MCP via `rmcp` is becoming standard.

### Defer

- 40 channels, P2P wire protocol, desktop app, migration engine.
- Full HTTP dashboard — gRPC + terminal streaming is enough for v1.
- "Hands" scheduling — brainstem has BrainScript `choose`/`escalate` instead.

---

## brainstem mapping

| OpenFang | brainstem |
|----------|-----------|
| `openfang-kernel` | `braind` session scheduler + policy |
| `openfang-runtime` | BrainScript VM + Ollama |
| `openfang-api` | gRPC services in `brain-proto` |
| `openfang-cli` | `brain` binary |
| SKILL.md | `.bs` BrainScript skills |
| Capability gates | compile-time privilege checks (handover) |
