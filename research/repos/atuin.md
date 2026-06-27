# Atuin (`atuinsh/atuin`)

**Why you care:** This is the closest production analog to brain-cli's planned architecture — thin CLI, long-lived daemon, gRPC over Unix socket, local SQLite state.

| | |
|---|---|
| **URL** | https://github.com/atuinsh/atuin |
| **Stars** | ~30k |
| **Last push** | 2026-06-23 |
| **License** | MIT |
| **Edition** | Rust 2024, MSRV 1.96 |

---

## What it does

Shell history replacement: SQLite-backed command log with context (cwd, exit code, duration), encrypted sync, and a ratatui search UI. Recent work moved hot paths (shell hooks) behind a **background gRPC daemon** with an in-memory search index.

---

## Process model

```
shell hook (atuin client) ──gRPC──► atuin-daemon ──► SQLite + search index
       │
       └── atuin CLI (search, sync, import, TUI)
```

- Daemon holds DB writers and expensive indexes; shell hooks stay fast via RPC with **per-RPC timeouts** so a stuck daemon never blocks the shell.
- CLI can connect to existing daemon or participate in spawn-on-first-client lifecycle (documented in community forum).
- Optional **sync server** (`atuin-server`) is a separate HTTP (axum) binary — not required for local-only use.

---

## Workspace layout

```
crates/
  atuin/              # CLI binary + TUI
  atuin-client/       # Library: DB, encryption, sync, settings
  atuin-common/       # Shared types, API models
  atuin-daemon/       # gRPC daemon (tonic)
  atuin-history/      # Sorting, stats
  atuin-dotfiles/     # Alias/var sync
  atuin-kv/           # Synced KV
  atuin-scripts/      # Script mgmt (minijinja)
  atuin-server/       # HTTP sync server
  atuin-server-*/     # DB backends (postgres, sqlite)
  atuin-nucleo/       # Fuzzy search (forked nucleo)
```

`AGENTS.md` at repo root documents crate roles — worth copying the pattern into `src/AGENTS.md`.

---

## Daemon architecture (recent)

Component-based, **event-driven** design inside `atuin-daemon`:

- Components implement a trait; communicate via broadcast event bus.
- Examples: History gRPC service, Search (nucleo index), Sync (background).
- Events like `HistoryEnded` trigger index updates without tight coupling.

This is a good mid-term pattern for `braind` when you add sessions + sync + tools.

---

## Key dependencies

| Area | Crates |
|------|--------|
| CLI | clap 4, ratatui, crossterm |
| Async | tokio (client often `current_thread`) |
| RPC | tonic 0.14, prost, protox (codegen) |
| HTTP server | axum (sync server only) |
| DB | sqlx + SQLite WAL; postgres on server |
| Errors | eyre (bins), thiserror (libs) |
| Logging | tracing + tracing-subscriber |
| Config | config + TOML |
| Crypto | PASETO V4, XSalsa20 (v1 legacy) |
| Test runner | **cargo-nextest** |

---

## Conventions worth stealing

1. **Hot path discipline** — `history start`/`end` skip DB init; document what must stay allocation-free.
2. **Workspace.dependencies** — all versions centralized; path deps with version for publishing.
3. **Typed IDs** — UUIDv7 newtypes (`HistoryId`, etc.).
4. **Migrations per crate** — never edit old migrations.
5. **`#![deny(unsafe_code)]`** on client crates.
6. **cargo-dist** profile for releases.

---

## brain-cli mapping

| Atuin | brain-cli |
|-------|-----------|
| `atuin` CLI | `brain` CLI |
| `atuin-daemon` | `braind` |
| `atuin-client` | `brain-core` client/session API |
| `atuin-common` + proto | `brain-proto` |
| gRPC over socket | Same (handover) |
| Ollama | (Atuin has sync server instead) |

**Read next:** [crabtalk](crabtalk.md) for stricter layer boundaries; [PATTERNS.md](../PATTERNS.md) for full synthesis.
