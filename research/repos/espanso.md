# Espanso (`espanso/espanso`)

**Why you care:** Classic **desktop daemon + CLI** split without async complexity — IPC crate, engine crate, platform injectors. Good reference for daemon lifecycle on macOS.

| | |
|---|---|
| **URL** | https://github.com/espanso/espanso |
| **Stars** | ~14k |
| **Last push** | 2026-06-22 |
| **License** | GPL-3.0 |

---

## What it does

Cross-platform text expander: background daemon watches keystrokes, matches triggers, injects expanded text. CLI for config, daemon management, package installs.

---

## Process model

```
espanso CLI ──IPC──► espanso daemon ──► espanso-engine
                           │
                    espanso-detect (input)
                    espanso-inject (output)
                    espanso-match / espanso-render
```

Daemon runs continuously; CLI sends commands over dedicated **IPC crate** (`espanso-ipc`), not gRPC.

---

## Workspace layout

```
espanso/              # Main binary (CLI + daemon entry)
espanso-engine/       # Core matching/expansion logic
espanso-ipc/          # Client ↔ daemon messages
espanso-config/       # YAML config
espanso-detect/       # Platform input detection
espanso-inject/       # Platform text injection
espanso-match/        # Trigger matching
espanso-render/       # Expansion rendering (forms, scripts)
espanso-clipboard/    # Clipboard integration
espanso-package/      # Package manager for expansions
espanso-kvs/          # Key-value store
espanso-modulo/       # Form UI (webview)
espanso-*-utils/      # Platform-specific helpers
```

**Pattern:** One crate per **capability** (detect, inject, match) — keeps platform `cfg` out of engine.

---

## Key dependencies

| Area | Crates |
|------|--------|
| Errors | anyhow, thiserror 1.x |
| Config | serde, YAML (serde_norway) |
| Logging | log (older stack; not tracing-first) |
| IPC | Custom (espanso-ipc) |
| Platform | windows crate, mac-utils |

Mostly **synchronous** — no tokio in core engine. Different from brain-cli but valid for CPU-bound local tools.

---

## Daemon lifecycle

- `espanso daemon` — run foreground daemon
- Service integration via CLI `service` subcommands (launchd/systemd)
- CLI communicates status, config reload, package ops over IPC

---

## Lessons for brain-cli

### Take

1. **Dedicated IPC crate** — even if you use tonic, keep wire types isolated (`brain-proto`).
2. **Split platform concerns** — macOS-first for brain-cli; don't pollute core with OS APIs.
3. **Reload without restart** — daemon handles `SIGHUP` or RPC reload for config/skills.

### Different from brain-cli

- No LLM, no gRPC, sync engine — but daemon/CLI **separation discipline** still applies.

---

## brain-cli mapping

| Espanso | brain-cli |
|---------|-----------|
| `espanso-ipc` | `brain-proto` |
| `espanso-engine` | `brain-core` VM |
| daemon binary | `braind` |
| CLI | `brain` |
