# Recurring patterns — Rust CLI & daemon projects

Synthesis from 10 CLI/daemon repos and 4 harness projects. Written for **brainstem** planning.

**Read first if you're deciding crate layout:** [atuin](repos/atuin.md) (daemon+CLI split), [crabtalk](repos/crabtalk.md) (layer boundaries), [PATTERNS § Recommendations](#recommendations-for-brainstem).

---

## 1. Workspace shape

Almost every mature project uses a **Cargo workspace** with shared `[workspace.package]` and `[workspace.dependencies]`.

| Pattern                                  | Examples                                                                  | Notes                                                              |
| ---------------------------------------- | ------------------------------------------------------------------------- | ------------------------------------------------------------------ |
| `crates/*` glob                          | Atuin, OpenFang, harness-rs                                               | Default for 5–20 crates                                            |
| Explicit member list                     | Moltis (59 crates), Vector                                                | Needed when optional/platform crates proliferate                   |
| Lib crates + thin bin                    | Atuin (`atuin` + `atuin-daemon`), Crabtalk (`crabtalkd` + `crabtalk-cli`) | Binaries are wiring; logic lives in libs                           |
| Single published bin, many internal libs | OpenFang, Moltis                                                          | One user-facing binary; workspace crates are implementation detail |
| Library-first, CLI is consumer           | ripgrep, Helix (`helix-core`)                                             | Even without a daemon, split reusable core from UX                 |
| `xtask/` crate                           | rust-analyzer, OpenFang                                                   | Build/release/doc automation outside main tree                     |
| `apps/` for secondary binaries           | Crabtalk, Moltis                                                          | Daemons, TUIs, channel bots as separate bins                       |

**brainstem handover already matches this:** `brainstem` (bin) + `braind` (bin) + `brain-core` + `brain-proto` under `src/crates/`. Good.

---

## 2. CLI stack

| Dependency | Who uses it | Role |
|------------|-------------|------|
| **clap 4** + `derive` | All projects | Universal. `env` feature common (Moltis, Starship). |
| **clap_complete** | OpenFang, Starship | Shell completions generation |
| **ratatui** + **crossterm** | Atuin, OpenFang, Crabtalk, Moltis | Full-screen TUI when needed |
| **dialoguer** / **indicatif** | Crabtalk, nextest | Interactive prompts, progress |
| **color-eyre** / **eyre** / **anyhow** | Atuin (eyre), Moltis (anyhow), nextest (color-eyre) | Binary error reporting; libs use `thiserror` |

**Pattern:** CLI parses args → opens transport to daemon (or spawns it) → streams/format results. **No business logic in CLI** beyond display and connection management (Atuin, Crabtalk, OpenFang all document this implicitly).

---

## 3. Daemon & IPC

| Transport | Projects | When |
|-----------|----------|------|
| **gRPC (tonic + prost)** | Atuin | Typed RPC, streaming, codegen; great for test clients |
| **Protobuf over UDS/TCP** | Crabtalk | Same benefits; custom framing in `transport` crate |
| **HTTP/WS (axum)** | Moltis, OpenFang, Vector API | Dashboard, browser clients, SSE streaming |
| **Custom IPC crate** | Espanso (`espanso-ipc`) | Lightweight message passing for OS-level daemon |
| **LSP (JSON-RPC)** | rust-analyzer | Domain protocol; same “long-lived server” model |

**Socket lifecycle patterns:**

1. **Systemd socket activation** — Atuin documents binding via service manager; client connects, manager starts daemon.
2. **First-client spawns daemon** — Atuin fallback: CLI connects, fails, forks daemon, passes bound socket to minimize races.
3. **`brain daemon` subcommand** — OpenFang (`openfang start`), Espanso (`espanso daemon`), Crabtalk (`crabtalkd run`).

**Default socket locations:** XDG runtime dir (`$XDG_RUNTIME_DIR/...`) appears in Atuin and is in brainstem handover. Good choice.

---

## 4. Async runtime

| Choice | Projects |
|--------|----------|
| **tokio** (full or selective features) | Atuin, Moltis, OpenFang, Crabtalk, Vector, harness-rs |
| **Sync / no async** | ripgrep, Starship, Espanso engine (mostly) |
| **current_thread tokio** | Atuin client hooks (low latency shell integration) |
| **multi_thread tokio** | Daemons, servers |

**Pattern:** Daemons are async; shell-hook hot paths may use `current_thread` or sync IPC to avoid scheduler overhead (Atuin explicitly optimizes `history start`/`end`).

---

## 5. Persistence

| Store | Projects | Use |
|-------|----------|-----|
| **SQLite** (sqlx or rusqlite) | Atuin, Moltis, OpenFang, harness-rs | Sessions, memory, config-adjacent state |
| **WAL mode** | Atuin, agnt/harness-rs | Concurrent readers + single writer |
| **Separate DBs per domain** | Atuin (history, KV, scripts, records) | Avoid one giant schema |
| **Sled / other** | Moltis (some subsystems) | Secondary indexes |

brainstem handover mentions session state and vars — SQLite in `brain-core` is aligned with the field.

---

## 6. Error handling & lint discipline

| Layer | Convention |
|-------|------------|
| Libraries | `thiserror` enums, typed errors |
| Binaries | `anyhow` or `eyre` with context |
| Strictness | Moltis: `#![deny(unsafe_code)]`, `unwrap_used = deny`. Atuin: `deny(unsafe_code)` on client crates. OpenFang: “zero clippy warnings” as marketing |

**Pattern:** Workspace-level `[workspace.lints]` is becoming standard (Moltis, Espanso, Vector). Worth adopting early.

---

## 7. Observability

| Crate | Usage |
|-------|-------|
| **tracing** + **tracing-subscriber** | Universal in daemons |
| `env-filter` feature | All async servers |
| JSON log feature | Production daemons (Atuin, Moltis, OpenFang) |
| **opentelemetry** | Moltis, Vector (heavy ops) |

Start with `tracing`; add OTLP when you need dashboards.

---

## 8. Config

| Format | Projects |
|--------|----------|
| **TOML** | Atuin, Crabtalk, Vector, Starship |
| **serde** + **config** crate | Atuin, nextest |
| **dirs** / **directories** | XDG paths everywhere |

**Pattern:** Config crate (`*-config`) validates on load; CLI `doctor`/`check` subcommands (OpenFang, agentic-harness, harness-rs).

---

## 9. Codegen & protocols

| Tool | Use |
|------|-----|
| **tonic-build** / **prost-build** | gRPC services (Atuin, brainstem plan) |
| **protox** | Atuin (proto without protoc) |
| **schemars** | Config/schema export (Moltis, Crabtalk) |

Keep `.proto` as source of truth; generate into `brain-proto` crate.

---

## 10. Agent-specific patterns (2025–2026)

These show up across Moltis, OpenFang, Crabtalk, harness-rs, agentic-harness:

| Concern | Typical crate split |
|---------|---------------------|
| Provider trait boundary | `*-providers` / `openfang-runtime` drivers |
| Tool execution + sandbox | `*-tools`, WASM (Moltis, OpenFang) or container |
| MCP | `rmcp` crate, `*-mcp` wrapper |
| Skills (markdown prompts) | `*-skills` |
| Sessions / memory | `*-sessions`, `*-memory` |
| Gateway / API surface | `*-gateway`, `openfang-api` |
| Policy / permissions | harness-rs `harness-permissions`, OpenFang capability gates |

**Crabtalk's layering doc is the best explicit boundary contract** in the set — runtime never initiates I/O; library routes; core is traits only.

---

## 11. Testing & harnesses

| Tool | Role |
|------|------|
| **cargo-nextest** | Atuin CI; subprocess-per-test; `.config/nextest.toml` |
| **kitest** | Build custom harnesses (`harness = false`) |
| **wiremock** / **mockito** | HTTP provider tests (Moltis) |
| **Integration tests → daemon** | Atuin, brainstem handover goal |
| **rstest** / **serial_test** | Parametrized and serial tests |

For brainstem: use **nextest** for integration tests against `braind` over gRPC; unit tests in `brain-core`.

---

## 12. Release & distribution

| Approach | Projects |
|----------|----------|
| **cargo-dist** | Atuin |
| **Single static binary** | OpenFang, Moltis marketing |
| **systemd unit in repo** | Vector, Espanso |
| **Cross.toml** | OpenFang |
| **Feature-gated channels** | aidaemon, Moltis (Telegram, Discord, …) |

Ship `brain` + `braind` in one release artifact; document launchd/systemd user units for macOS.

---

## 13. Documentation for contributors

| Artifact | Examples |
|----------|----------|
| **AGENTS.md** | Atuin, OpenFang, rust-analyzer — agent/human onboarding |
| **CONTRIBUTING architecture section** | Crabtalk (layer table), Moltis (crate map) |
| **RFC / dev book** | Crabtalk (mdBook) |

brainstem already has ICM + HANDOVER; add a short `src/AGENTS.md` when workspace lands (Atuin model).

---

## Recommendations for brainstem

Prioritized from patterns + HANDOVER alignment:

### Do now (bootstrap)

1. **Workspace under `src/`** with `brainstem`, `braind`, `brain-core`, `brain-proto` — match Atuin/Crabtalk split.
2. **tonic + prost** on Unix socket — Atuin proves this for local single-user; handover already chose it.
3. **clap 4** thin CLI; all session/VM logic in `brain-core`.
4. **thiserror** in libs, **anyhow** in bins.
5. **tracing** from day one.
6. **cargo-nextest** in CI when tests exist.

### Do soon (Phase 1)

7. **Daemon lifecycle:** support `braind` user service + first-client spawn (Atuin forum post + implementation).
8. **Layer rules** — steal Crabtalk's table: core = types/traits; runtime = agent loop; CLI = display only.
9. **`brain doctor`** — config, socket, Ollama reachability (OpenFang/agentic-harness pattern).
10. **SQLite** for sessions/vars with WAL.

### Defer / avoid early

11. **59 crates** (Moltis) — start with 4–6; split when compile times or boundaries hurt.
12. **HTTP dashboard** — gRPC first; axum admin port later if needed (OpenFang bundles both; you don't need both in v1).
13. **WASM sandbox** — trait boundary yes; wasmtime integration later (OpenFang/Moltis).

### Harness repos to watch

- **harness-rs** — closest “coding agent harness” modularization; good crate naming reference.
- **agentic-harness** — smallest end-to-end CLI+SDK story.
- **Crabtalk** — best architecture documentation for daemon boundaries.

### Reference reading order

1. [atuin](repos/atuin.md) — your daemon model
2. [crabtalk](repos/crabtalk.md) — layer boundaries
3. [harness-rs](repos/harness-rs.md) — agent loop decomposition
4. [ripgrep](repos/ripgrep.md) — CLI polish without bloat
5. [openfang](repos/openfang.md) — what “agent OS” looks like at scale (cautionary + aspirational)
