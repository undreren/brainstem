# agentic-harness (`codejunkie99/agentic-harness`)

**Why you care:** Small, focused **agent SDK + CLI** — good minimal reference for bootstrap scope and developer ergonomics (`wizard`, `doctor`, `smoke`).

| | |
|---|---|
| **URL** | https://github.com/codejunkie99/agentic-harness |
| **Stars** | ~79 |
| **Last push** | 2026-05-15 |
| **License** | Apache-2.0 |
| **Version** | 0.1.1 |

---

## What it does

Rust-native agent runtime and CLI: agents read repos, plan, edit files, run tests. Ship same binary to laptop, CI, remote sandbox, or edge.

**No JavaScript** — explicit positioning.

---

## Workspace (tiny)

```
crates/
  agentic-harness/       # SDK — registry, context, sessions, roles, skills, tools, HTTP
  agentic-harness-cli/   # CLI binary
  agentic-harness-score/ # Scoring/eval
examples/hello-world/
```

Only **4 workspace members** — opposite of Moltis.

---

## Key dependencies

clap 4, reqwest (blocking + rustls), serde, serde_json, regex, thiserror, tempfile.

Minimal stack — no tokio in workspace deps (blocking HTTP for simplicity).

---

## CLI commands

| Command | Purpose |
|---------|---------|
| `wizard` | Interactive setup |
| `doctor` | Health check |
| `smoke` | Post-install E2E |
| `code` | Run coding agent |
| `new` / `template` | Scaffold |
| `host` | HTTP server mode |
| `build` / `dev` / `run` | Workspace workflows |
| `package` | Release packaging |

---

## Architecture

- **SDK-first** — CLI is thin wrapper over `agentic-harness` library.
- **Roles, skills, tools** registry in SDK.
- **HTTP serving** for remote/CI invocation.
- Templates for agent workspaces.

---

## Lessons for brain-cli

### Take

1. **`doctor` + `smoke`** — copy verbatim into `brain` CLI vocabulary.
2. **Tiny workspace** — proves you don't need 20 crates to ship v0.1.
3. **Template/scaffold** — `brain new skill` pattern.
4. **Package command** — release manifest + checksums.

### Different

- Blocking reqwest vs tokio+gRPC — brain-cli handover chose async daemon.
- HTTP host vs gRPC — different wire protocol, same "serve" idea.

---

## brain-cli mapping

| agentic-harness | brain-cli |
|-----------------|-----------|
| SDK crate | `brain-core` |
| CLI crate | `brain` |
| `doctor` | `brain doctor` (Ollama, socket, config) |
| `host` | `braind` |
| skills registry | BrainScript skills on disk |

Best read as **CLI UX and scope control** reference — keep v1 this small internally even if workspace grows later.
