# Moltis (`moltis-org/moltis`)

**Why you care:** State-of-the-art **personal agent server** in Rust — shows how far a modular workspace can go, and what feature explosion looks like when you say yes to every channel.

| | |
|---|---|
| **URL** | https://github.com/moltis-org/moltis |
| **Stars** | ~2.8k |
| **Last push** | 2026-06-20 |
| **License** | MIT |
| **Edition** | Rust 2024, MSRV 1.91 |

---

## What it does

Single-binary personal agent server: multi-provider LLMs, voice, memory, Telegram/WhatsApp/Discord/Teams/Matrix/Signal, MCP, browser automation, WASM tools, sandboxed execution (Docker/Apple Container), web UI.

~270k LoC across **59 workspace crates**.

---

## Process model

```
moltis CLI ──► moltis-gateway (HTTP/WS) ──► agents loop + tools
                    │
                    ├── channels (telegram, slack, …)
                    ├── mcp
                    ├── memory (sqlite + vectors)
                    └── providers (OpenAI, Ollama, …)
```

Not gRPC — **axum** gateway with WebSocket RPC. GraphQL also present. Designed as always-on server, not shell-hook latency sensitive.

---

## Core crate map (abbreviated)

| Crate | ~LoC | Role |
|-------|------|------|
| `moltis-gateway` | 37k | HTTP/WS server, RPC, auth, wiring |
| `moltis-tools` | 37k | Tool execution, sandbox, WASM |
| `moltis-providers` | 19k | LLM providers |
| `moltis-agents` | 15k | Agent loop, streaming |
| `moltis-chat` | 14k | Chat engine |
| `moltis-config` | 10k | Config validation |
| `moltis-cli` | 5k | CLI entry |
| `moltis-sessions` | 4k | Session persistence |
| `moltis-protocol` | 1k | Wire types |
| `moltis-service-traits` | 1k | Shared service interfaces |

Plus ~45 integration crates (telegram, discord, voice, …).

---

## Key dependencies

| Area | Crates |
|------|--------|
| Server | axum 0.8, tower, tower-http, hyper |
| Async | tokio full |
| DB | sqlx sqlite (patched fork for dep conflicts) |
| LLM | async-openai, genai, llama-cpp-2 |
| Sandbox | wasmtime 36, portable-pty |
| MCP | agent-client-protocol |
| Observability | opentelemetry, tracing, metrics |
| CLI | clap 4 |
| Security | argon2, webauthn, secrecy |
| Allocator | tikv-jemallocator (release) |

**Lint policy:** `unsafe_code = deny`, `unwrap_used = deny`, `expect_used = deny` workspace-wide.

---

## Architectural patterns

1. **`moltis-service-traits`** — shared interfaces before impl crates; good for test doubles.
2. **Feature explosion via one crate per integration** — compile-time isolation; cost is workspace complexity.
3. **`default-members`** in workspace — `cargo build` builds the world without listing every optional crate.
4. **`moltis-ctl`** — separate control binary pattern (like `brain` vs `braind` could add `brainctl` later).

---

## Lessons for brainstem

### Take

- Provider trait boundary in dedicated crate (`moltis-providers` → `brain-provider` or inside `brain-core` submodule).
- `service-traits` pattern for session store, tool runtime, LLM provider.
- `doctor`/onboarding flows in CLI crate.
- nextest config (`.config/nextest.toml` in repo).

### Avoid in v1

- 59 crates — you'll drown. Start with 4–6.
- Every chat channel as its own crate — brainstem is local CLI first.
- GraphQL + HTTP + WS + gRPC all at once — pick gRPC per handover.

---

## brainstem mapping

Moltis is the "everything bagel" reference. Use it to see **which crates you'll eventually need**, not which to build on day one.

| Moltis (eventually) | brainstem v1 |
|---------------------|--------------|
| `moltis-agents` + `moltis-chat` | `brain-core` agent loop |
| `moltis-providers` | Ollama provider trait |
| `moltis-tools` | tool runtime (subset) |
| `moltis-sessions` | session manager in `braind` |
| `moltis-gateway` | defer; gRPC only |
| `moltis-skills` | BrainScript skills |
