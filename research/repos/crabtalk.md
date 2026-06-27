# Crabtalk (`crabtalk/crabtalk`)

**Why you care:** Best-in-class **layering documentation** for an agent daemon. Explicit rules about what each crate may do — directly applicable to brainstem crate boundaries.

| | |
|---|---|
| **URL** | https://github.com/crabtalk/crabtalk |
| **Stars** | ~720 |
| **Last push** | 2026-06-20 |
| **License** | MIT |
| **Edition** | Rust 2024 |

---

## What it does

Agent daemon (`crabtalkd`) with built-in tools, MCP, skills (markdown prompts), and platform clients (TUI, Telegram, WeChat). Package manager (`crabup`) for installing daemon and apps.

---

## Process model

```
Client (TUI / Telegram / app) ──UDS/TCP protobuf──► crabtalkd
                                                      │
                                              Runtime + Env
                                                      │
                                              LLM providers (crabllm)
```

- **In-process** mode also supported for embedding.
- Protocol: `ClientMessage` / `ServerMessage` (protobuf).
- External LLM implementations live in separate **`crabllm`** repo; `model` crate wraps them.

---

## Layering (from CONTRIBUTING.md)

```
Layer 0 — core (wcore)     Agent, Session, Runtime, Protocol, traits
Layer 1 — model, transport, command   (independent backends)
Layer 2 — runtime          Env, tool dispatch, MCP, skills, memory
Layer 3 — crabtalk lib     Hooks, storage, builder
Layer 4 — crabtalkd, sdk, tui, apps/
```

### Boundary contracts (the good stuff)

| Rule | Implication |
|------|-------------|
| **Runtime never initiates I/O** | Only responds; no sockets/timers |
| **Crabtalk lib never interprets tool semantics** | Routes only |
| **SDK has no runtime/model deps** | Client adapters stay thin |
| **Core = traits + types only** | If core pulls runtime, abstraction is wrong |
| **`Env` is the seam** | Library constructs runtime, receives tool calls via events |

---

## Workspace layout

```
apps/
  daemon/       crabtalkd
  tui/          crabtalk-cli
  crabup/       package manager
  telegram/, wechat/, cron/, search/
crates/
  core/         wcore — types & traits
  runtime/      engine (no I/O initiation)
  crabtalk/     library facade
  transport/    UDS + TCP
  sdk/          client RPC
  mcp/, memory/, hooks/, command/
```

---

## Key dependencies

| Area | Crates |
|------|--------|
| CLI | clap 4, ratatui, crossterm, dialoguer |
| Async | tokio (multi-thread) |
| RPC | prost 0.13, custom transport |
| HTTP | axum 0.8 (limited features), hyper |
| MCP | rmcp 1.3 |
| LLM | crabllm-provider (external) |
| Errors | anyhow, thiserror |

---

## What to steal for brainstem

1. **CONTRIBUTING layer table** — adapt for `brain-core` / `braind` / `brainstem`.
2. **"Where does my feature go?"** decision matrix.
3. **Separate transport crate** if you add TCP debug port alongside UDS.
4. **RFC/mdBook** for protocol decisions — overkill for v1 but good habit.

---

## brainstem mapping

| Crabtalk | brainstem |
|----------|-----------|
| `wcore` | BrainScript types + frame/var traits in `brain-core` |
| `runtime` | VM / compiler runtime (no direct I/O) |
| `crabtalkd` | `braind` |
| `sdk` | gRPC client in CLI + test helpers |
| `transport` | tonic server in `braind` |
| Skills (markdown) | BrainScript `.bs` skills (stronger than markdown) |

**Caution:** Crabtalk is younger and smaller than Atuin/OpenFang — patterns are well-documented but less battle-tested at scale.
