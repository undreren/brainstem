# Brainstem — handover

**Status:** Design / bootstrap (June 2026)  
**Repo:** `~/Projects/brainstem` (clone path; may still be `brain-cli` on disk until renamed)  
**Binaries:** `brain` (CLI) · `braind` (daemon)  
**Owner context:** Kasper — Mac Studio (32-core, 96 GB unified) arriving end of next month; local MLX/Ollama stack; Cursor/Co for quality work; BrainScript as the agent programming language.

**Purpose:** Canonical architecture, API, and implementation plan for **brainstem** — a Rust-native agent harness with a **thin CLI** (`brain`), **gRPC daemon** (`braind`), **BrainScript** execution, and **ICM** integration. This document is the single handover for any agent or human continuing the work.

**Lineage:**

| Artifact | Path | Role |
|----------|------|------|
| Bash harness spike | `~/Projects/agent-funsies/harness.sh` | Proved stack frames, vars, tools, spill, plugins |
| BrainScript drafts | `~/Projects/agent-funsies/BrainScript/*.bs` | Weekend + ChessNews reference programs |
| ICM methodology | `~/Projects/icm` | File-backed assistant repos; playbooks → BrainScript over time |
| ICM harness discussion | `~/Projects/icm-agent/icm_harness_discussion_summary.md` | FSM, slots, modes, tiered cognition |

---

## 1. Vision (one paragraph)

**Agents should program themselves in BrainScript (`.bs`), not markdown plans.** Ad-hoc requests either match an existing skill or synthesize new BrainScript that the harness can **compile, privilege-check, and run**. Humans tighten generated plans with `brain prompt … --emit-plan --no-execute`, commit `.bs` files, and promote one-offs to named skills. Cognition is a **typed control-flow primitive** (`choose`, `reasoning`, `escalate`, `with`), not prompt soup. Over time, ICM playbooks and procedural docs in assistant repos are replaced by BrainScript agents checked into those repos or loaded from `brainstem`.

---

## 2. Non-goals (v1)

- Multi-provider LLM (OpenAI, Anthropic) — **Ollama only** in v1; trait boundary required from day one.
- Cloud deployment / multi-tenant daemon — **local single-user** first.
- Full BrainScript language implementation in v1 — **parser subset + compile checks + `--emit-plan`** before full runtime.
- Replacing Cursor — parallel path for local/offline agent execution and plan codegen.
- Windows support — macOS first (MLX/Ollama on Apple Silicon).

---

## 3. System architecture

### 3.1 Process model

```
┌──────────────┐     gRPC (protobuf)      ┌─────────────────────────────────┐
│  brain       │ ───────────────────────► │  braind (daemon)                │
│  (thin CLI)  │ ◄─────────────────────── │  - session manager              │
└──────────────┘     unix domain socket   │  - BrainScript VM / compiler    │
       │                                  │  - Ollama provider              │
       │ stdin/stdout (human)             │  - tool runtime                 │
       ▼                                  │  - ICM index (optional)         │
  interactive TTY                         └──────────────┬──────────────────┘
                                                           │
                                                           ▼
                                                  Ollama HTTP API
                                                  (127.0.0.1:11434)
```

**Why daemon + gRPC:**

- **Long-lived** Ollama connections, warm models, session state, var store, escalation stacks survive CLI exits.
- **Multiple clients:** CLI, future TUI, IDE plugin, tests — same runtime.
- **Thin CLI:** argument parsing, formatting, streaming display — no business logic duplication.
- **Testability:** integration tests talk to `braind` over gRPC without shelling out per assertion.

**Default transport (v1):** Unix domain socket at `$XDG_RUNTIME_DIR/brain/braind.sock` (fallback `~/.local/run/brain/braind.sock`). Optional TCP `127.0.0.1:7357` for debugging.

### 3.2 Crate layout (target workspace)

Current bootstrap: single crate `brain_core` in `src/` (code root). **Repo root is ICM-only** — no `Cargo.toml` at root. Migrate to workspace before Phase 1 ships:

```text
brainstem/                     # ICM root — design, brainscript, navigation
├── design/                    # this document
├── brainscript/               # language spec + examples
└── src/                       # ALL code artifacts
    ├── Cargo.toml             # workspace root (future)
    ├── src/lib.rs             # bootstrap crate entry
    ├── proto/brain/v1/        # source .proto files
    └── crates/                # (future)
        ├── brainstem/         # clap CLI crate; binary `brain`
        ├── braind/            # daemon binary (`braind`)
        ├── brain-core/        # runtime: sessions, vars, frames, escalation
        ├── brain-proto/       # prost/tonic generated + hand-written helpers
        ├── brain-script/      # lexer, parser, AST, typecheck, privilege checker
        ├── brain-ollama/      # Ollama provider (v1 sole LLM backend)
        └── brain-icm/         # CONTEXT.md index compiler (Phase 2+)
```

**Do not duplicate logic** — extract to `src/crates/` as modules stabilize.

### 3.3 Layered responsibilities

| Layer | Owns | Must not own |
|-------|------|----------------|
| **brainstem** | Args, config files, TTY UX, gRPC client, output formatting | LLM calls, tool execution |
| **braind** | gRPC server, session lifecycle, config hot-reload | Heavy parsing (delegates to brain-script) |
| **brain-core** | VM, var store, frame stack, escalation, tool router | Transport |
| **brain-script** | Parse, typecheck, emit IR, `--emit-plan` synthesis schema | HTTP to Ollama |
| **brain-ollama** | Chat completions, tool_calls JSON, streaming | Agent policy |
| **brain-icm** | Index compile, route scoring | Playbook markdown execution (deprecated path) |

---

## 4. BrainScript runtime semantics (harness contract)

The Rust runtime must implement the semantics agreed in design discussions. **Reference programs:** `agent-funsies/BrainScript/WeekendAgent.bs`, `ChessNewsAgent.bs`.

### 4.1 Core primitives

| Construct | Runtime behavior |
|-----------|------------------|
| `when` | Deterministic branch on values (tool results, comparisons). No LLM. |
| `choose` | Harness injects **forced tool** `make_choice` with `option: enum`, `reasoning: string` (required). Binds `reasoning` keyword. |
| `refuse` / `escalate` | Suspend frame; push `EscalationFrame`; prompt supervisor (`with` parent or user). |
| `with Agent x { }` | New stack frame: agent's model, system, tools, skills; parent conversation invisible. |
| `call Tool(...)` | Execute tool; large results → `Var` (spill). |
| `read var as html` | Load var into frame context (bounded excerpt + spill hint). |
| `for each x in xs with Agent` | Sequential inner frames (v1); parallel later. |
| `on_demand skill` | Anonymous skill; **compile-time privilege check** against enclosing agent manifest. |
| `run Agent { skill: … }` | Entrypoint: bind prompt, execute skill, `respond`. |

### 4.2 Privilege model (compile-time)

Before execution or `--emit-plan` acceptance:

1. Every `call Tool(T)` → `T ∈ agent.tools`.
2. Every `with A` → `A ∈ agent.agents`.
3. Every `run skill S` / internal skill ref → `S ∈ agent.skills` or legal `on_demand` in scope.
4. Tool `frames: outer_only | inner_only` enforced at compile + runtime (maps to bash harness `PLUGIN_FRAMES`).

**Compile failure = plan cannot run.** This is the guardrail for "agents programming themselves."

### 4.3 Escalation stack

```rust
// Conceptual — lives in brain-core
struct EscalationFrame {
    session_id: String,
    frame_id: u64,
    suspended_at: ChoiceSite,
    escalator: AgentRef,
    issue: String,
}

struct Resolution {
    decision: String,
    rationale: Reason,
    inject_context: String,  // trickles to child frame messages
}
```

Supervisor `choose`: escalate further | resolve with binding. On resolve: pop frame, inject context, resume `choose`.

### 4.4 IR pipeline

```text
.bs source → AST → Typed AST → BrainIR (JSON, stable) → VM opcodes
                              ↘ human-readable emit (--emit-plan)
```

Store **BrainIR** in session logs for replay/debug. Version field required (`brain_ir_version: "1"`).

---

## 5. LLM provider abstraction (Ollama v1)

### 5.1 Trait boundary

```rust
// brain-core or brain-ollama — implement before second provider
#[async_trait]
pub trait LlmProvider: Send + Sync {
    async fn chat(&self, req: ChatRequest) -> Result<ChatResponse, LlmError>;
    async fn chat_stream(&self, req: ChatRequest) -> Result<ChatStream, LlmError>;
    fn provider_id(&self) -> &str;  // "ollama"
}
```

### 5.2 Ollama mapping (v1)

- Endpoint: `POST /api/chat` (not `ollama run`).
- `messages[]`, `tools[]` JSON Schema, `stream: true|false`, `think: false` default.
- Tool results: `{ role: "tool", tool_name, content }` — **never masquerade as user**.
- `keep_alive` configurable per agent / session.
- Model override: CLI `--model-override` → session → per-`with` block optional override.

### 5.3 Config file (`~/.config/brain/config.toml`)

```toml
[ollama]
host = "http://127.0.0.1:11434"
default_model = "gemma4:12b-mlx"
keep_alive = "10m"
num_ctx = 8192

[daemon]
socket = "~/.local/run/brain/braind.sock"
log = "~/.local/state/brain/braind.log"

[defaults]
max_turns = 30
max_frame_depth = 3
spill_threshold_bytes = 8192
```

---

## 6. Protobuf specification

**Source of truth:** `src/proto/brain/v1/harness.proto`  
**Package:** `brain.v1`  
**Codegen:** `prost` + `tonic` in `brain-proto` crate; `buf` or `cargo build` script for generation.

### 6.1 Services overview

| Service | Responsibility |
|---------|----------------|
| `DaemonService` | Health, version, shutdown, config snapshot |
| `SessionService` | Create/destroy sessions, attach working directory |
| `RunService` | Execute BrainScript file, prompt, interactive chat |
| `CompileService` | Parse + typecheck + privilege check; emit plan |
| `StreamService` | Bidirectional streaming for interactive mode |

### 6.2 Key RPCs

```protobuf
service RunService {
  rpc RunScript(RunScriptRequest) returns (stream RunEvent);
  rpc Prompt(PromptRequest) returns (stream RunEvent);
  rpc Chat(stream ChatClientMessage) returns (stream ChatServerMessage);
}

service CompileService {
  rpc Compile(CompileRequest) returns (CompileResponse);
  rpc EmitPlan(EmitPlanRequest) returns (EmitPlanResponse);
}
```

### 6.3 Run modes (`RunFlags`)

| Flag | CLI | Behavior |
|------|-----|----------|
| `EXECUTE` | default | Compile (if needed) and run |
| `EMIT_PLAN` | `--emit-plan` | Return generated/normalized `.bs`; no execution |
| `NO_EXECUTE` | `--no-execute` | Implies emit or compile-only |
| `DRY_RUN` | `--dry-run` | Validate + simulate tool routing; no LLM/tool side effects |
| `INTERACTIVE` | `--interactive` / `brain chat` | Bidirectional stream; may end in run or emit |

### 6.4 Event stream (`RunEvent`)

Clients must handle ordered events for UX and logging:

- `SESSION_STARTED`, `FRAME_ENTERED`, `FRAME_EXITED`
- `TOOL_CALL_STARTED`, `TOOL_CALL_FINISHED`
- `CHOICE_REQUESTED`, `CHOICE_MADE` (includes `reasoning`)
- `ESCALATION_RAISED`, `ESCALATION_RESOLVED`
- `LLM_TURN_STARTED`, `LLM_TURN_FINISHED` (optional token counts)
- `VAR_SPILLED`, `LOG_LINE`
- `PLAN_EMITTED` (body = `.bs` text)
- `RESPOND` (final user-facing text)
- `ERROR` (terminal)

### 6.5 Full proto file

See `src/proto/brain/v1/harness.proto` in this repo for complete message definitions.

---

## 7. CLI specification

**Binary name:** `brain`  
**Daemon binary:** `braind`  
**Config precedence:** flags > env (`BRAIN_*`) > config file > defaults.

### 7.1 Top-level commands

```text
brain daemon start|stop|status|run-foreground
brain prompt <text> [options]
brain run <file.bs> [options]
brain check <file.bs> [options]
brain compile <file.bs> [options]
brain chat [options]
brain session list|show|kill <id>
brain config show|validate
brain version
```

### 7.2 `brain prompt` (primary ad-hoc entry)

```bash
brain prompt "Please squorkle all the bargles" \
  --agent Squorkler \
  --agent-file ./BrainScript/Squorkler.bs \
  --model-override devstral-2:123b \
  --emit-plan \
  --no-execute \
  --workdir ~/Projects/my-icm-repo
```

| Flag | Description |
|------|-------------|
| `--agent <name>` | Agent definition to use (must exist in agent file or registry) |
| `--agent-file <path>` | `.bs` or manifest path; default search `BrainScript/`, `./brainscript/` |
| `--model-override <model>` | Ollama model tag for this session |
| `--skill <name>` | Force existing skill instead of synthesis |
| `--emit-plan` | Output BrainScript plan to stdout (or `--out plan.bs`) |
| `--no-execute` | Never run tools/LLM execution; compile/synthesize only |
| `--dry-run` | Validate routing without side effects |
| `--workdir <path>` | ICM repo root or project root (tools, grounding paths) |
| `--mode ask\|plan\|command` | Permission lattice (default `command`) |
| `--format text\|json` | Output format |
| `--session <id>` | Resume session |

**Stdout (`--emit-plan`):** valid `.bs` fragment or full file (compiler normalizes).  
**Stderr:** compile diagnostics, privilege warnings, suggested skill name promotion.

### 7.3 `brain run`

```bash
brain run ./BrainScript/WeekendAgent.bs
brain run ./BrainScript/ChessNewsAgent.bs --model-override gemma4:31b-mlx
```

Executes `run` entrypoint in file. Non-zero exit on compile error, runtime error, or `ERROR` event.

### 7.4 `brain check` / `brain compile`

```bash
brain check ./BrainScript/ChessNewsAgent.bs --strict
brain compile ./BrainScript/ChessNewsAgent.bs --out build/ChessNewsAgent.bir.json
```

- `check`: exit 0 iff parse + typecheck + privileges pass.
- `compile`: emit BrainIR JSON for inspection/tests.

### 7.5 `brain chat` (interactive / cozy mode)

```bash
brain chat --workdir ~/Projects/assistant --agent Router
```

**UX goals:**

- Line-oriented REPL with optional rustyline/readline editing.
- **Cozy:** conversation first; agent may suggest skill match or offer to generate a plan.
- **Mode indicator** in prompt: `[ask]`, `[plan]`, `[command]`.
- Slash commands: `/mode plan`, `/emit`, `/run last-plan`, `/session`, `/quit`.
- **No work until agreed:** in `ask` mode, no tools; in `plan` mode, emit only; `command` executes.
- Streaming assistant tokens + tool call summaries inline.

**Flow example:**

```text
brain> hey, what's in my notes area?
[ask] … describes from ICM index …
brain> /mode plan
brain> splork the latest bargle
[plan] Matched playbook splork_latest_bargle → generating BrainScript…
--- emitted plan.bs ---
brain> /mode command
brain> /run last-plan
[command] Running… Wrote bargles/splork-2026-06-24.md
```

### 7.6 `brain daemon`

```bash
brain daemon start          # launchd-compatible foreground fork for dev
brain daemon run-foreground # debug in terminal
brain daemon status         # pid, socket path, version, active sessions
brain daemon stop
```

CLI auto-starts daemon on first command if socket missing (configurable `auto_start = true`).

### 7.7 Exit codes

| Code | Meaning |
|------|---------|
| 0 | Success |
| 1 | Runtime / agent error |
| 2 | Compile / privilege error |
| 3 | Daemon unavailable |
| 4 | Invalid CLI usage |

---

## 8. Tool runtime

Port concepts from `agent-funsies/harness.sh`:

| Feature | v1 behavior |
|---------|-------------|
| Builtin tools | `alloc_var`, `set_var`, `get_var`, `subagent`, `use_var`, `for_each`, `return_result`, `make_choice` |
| Plugin tools | BrainScript `tool` blocks: `script: bash`, `python3`, `harness "name"` shim |
| Var spill | Auto over `spill_threshold_bytes`; `__N` implicit names |
| `$var` substitution | In tool string args before execution |
| Frame policies | `outer_only`, `inner_only`, `all` on tool defs |
| Working dir | Session `workdir`; grounding globs resolved relative |

**Tool execution sandbox (v1):** run scripts in session `workdir`; timeout + max output bytes; no network except explicit `curl` tool.

---

## 9. ICM integration

### 9.1 Relationship

ICM repos (`AGENTS.md`, `CONTEXT.md`, `.playbooks/`) remain navigable by humans and cloud agents. **brainstem** adds:

1. **Index compiler** (`brain-icm`): parse CONTEXT.md → routing JSON (see icm-agent handover §4.2).
2. **Router agent** (BrainScript): `pick_area` / `pick_playbook` → migrate to `choose` + scored routing.
3. **Replacement path:** playbooks → `.bs` skills; `brain check` in CI for committed agents.

### 9.2 Working directory convention

When `--workdir` points at an ICM repo:

- Load root `CONTEXT.md` + `AGENTS.md` into router context (bounded).
- Grounding paths in agent defs resolve under workdir.
- Generated plans written to `brainscript/generated/<timestamp>-<slug>.bs` unless `--out` set.

### 9.3 Modes lattice (from ICM harness discussion)

| Mode | Tools | LLM execution |
|------|-------|---------------|
| `ask` | read-only index + file tools | Q&A only |
| `plan` | + compile/emit | synthesize BrainScript, no run |
| `command` | full agent manifest | execute skills |

---

## 10. Testing methodology

### 10.1 Pyramid

```text
        ┌─────────────┐
        │  e2e (few)  │  brain run WeekendAgent.bs against mock Ollama
        ├─────────────┤
        │ integration │  gRPC client ↔ braind ↔ wiremock Ollama
        ├─────────────┤
        │  contract   │  proto round-trip, golden RunEvent streams
        ├─────────────┤
        │  unit       │  parser, typecheck, privileges, var spill
        └─────────────┘
```

### 10.2 Golden fixtures

```text
src/tests/fixtures/
├── brainscript/           # .bs inputs
├── brainir/               # expected IR JSON
├── compile_errors/        # .bs that must fail with diagnostic codes
├── ollama/                # recorded /api/chat JSON sequences
└── grpc/                  # expected RunEvent streams (jsonl)
```

### 10.3 Test harness tooling

| Tool | Use |
|------|-----|
| `insta` | Snapshot diagnostics, emitted plans, IR |
| `wiremock` or `mockito` | Ollama HTTP |
| `tonic` test client | gRPC integration |
| `tempfile` | Session workdir isolation |
| `cargo nextest` | Fast parallel test runs |

### 10.4 Deterministic layers (must not use LLM)

- Parser / lexer
- Typechecker / privilege checker
- `when` branch evaluation
- Tool schema validation
- Var spill / `$var` resolution
- Escalation stack push/pop / inject
- ICM index parse

### 10.5 LLM-in-tests policy

- **Default:** mock Ollama with fixture tool_calls sequences (from weekend-agent successful run).
- **Optional nightly:** `BRAIN_LIVE_OLLAMA=1` gated tests against real local model.
- **Never** block CI on live LLM.

### 10.6 Compile error codes (stable)

| Code | Meaning |
|------|---------|
| `E001` | Parse error |
| `E010` | Unknown tool |
| `E011` | Unknown agent |
| `E012` | Unknown skill |
| `E020` | Type mismatch |
| `E030` | Privilege violation |
| `E040` | Frame policy violation |

### 10.7 CI pipeline (GitHub Actions)

1. `cd src && cargo fmt --check && clippy -D warnings && cargo test`
2. `buf lint` (proto)
3. `brain check` on `brainscript/examples/*.md` (or extracted `.bs`)
4. MSRV pin (Rust 1.85+ for edition 2024 if used)

---

## 11. Observability & logging

| Stream | Contents |
|--------|----------|
| `braind.log` | Structured JSON: session_id, frame_depth, tool, duration_ms |
| Session dir | `~/.local/state/brain/sessions/<id>/messages.jsonl`, `vars/`, `trace.jsonl` |
| CLI `--verbose` | Echo RunEvents to stderr |
| `RUST_LOG` | `brain_core=debug`, `brain_ollama=debug` |

**Privacy:** sessions may contain repo file contents; default local-only, no telemetry.

---

## 12. Security (local v1)

- Daemon listens **loopback / unix socket only**.
- Tool scripts: configurable allowlist (`bash`, `python3`); no arbitrary shell from model text.
- `curl` tool: https only; max bytes; timeout.
- BrainScript `on_demand` cannot expand agent privileges — compile-time enforced.
- Escalation to user: explicit stdin prompt in CLI for unresolved frames.

---

## 13. Migration from bash harness

| bash harness | Rust brain |
|--------------|------------|
| `harness.sh` | `braind` + `brain-core` |
| `weekend-agent.sh` | `brain run WeekendAgent.bs` |
| `plugins/*.sh` | BrainScript `tool` blocks or Rust builtins |
| `MESSAGES_FILE` | Session `messages.jsonl` |
| `VARS_DIR` | Session `vars/` + manifest |
| `run_subagent_frame` | `with Agent` frame |
| `for_each` builtin | `for each` in BrainScript |

**Parity milestone:** `WeekendAgent.bs` and `ChessNewsAgent.bs` produce identical stdout/output files as bash agents with mocked LLM sequences, then with live Ollama.

---

## 14. Implementation roadmap

### Phase 0 — Bootstrap (this repo state)

- [x] ICM repo init
- [x] Handover document
- [x] Proto draft
- [x] Empty `brain_core` crate under `src/`
- [x] Reference programs in `brainscript/examples/*.md` (fenced `bs` blocks; sourced from `agent-funsies/BrainScript/`)

### Phase 1 — Daemon skeleton (2 weeks)

- Workspace split crates
- `braind` gRPC server: `DaemonService`, health, version
- `brain` CLI: `version`, `daemon status`, `config show`
- Ollama ping / list models

### Phase 2 — Compile path (2–3 weeks)

- BrainScript lexer/parser (subset: tools, agents, skills, `when`, `call`, `run`)
- Privilege checker
- `brain check`, `brain compile`
- `CompileService` gRPC

### Phase 3 — Execute deterministic skills (2 weeks)

- Tool runtime: bash/python3 scripts, var spill
- `WeekendAgent.bs` runs **without LLM** (all `when`/`call`)
- `RunService` + event stream

### Phase 4 — Cognition primitives (3 weeks)

- `choose` / `make_choice` forced tool
- `with` frames + Ollama chat loop
- `reasoning` binding
- Mock-LLM tests for chess inner frames

### Phase 5 — Escalation (2 weeks)

- Escalation stack + supervisor resolution
- CLI user prompt on top-level refuse

### Phase 6 — Emit plan (2 weeks)

- `EmitPlan` RPC + `brain prompt --emit-plan --no-execute`
- Plan synthesis prompt template + response extraction
- `on_demand skill` parsing

### Phase 7 — Interactive (2 weeks)

- `brain chat` bidi stream
- Mode lattice ask/plan/command
- Slash commands

### Phase 8 — ICM router (ongoing)

- `brain-icm` index compiler
- Router BrainScript agent for ICM repos
- Deprecate markdown playbook execution path

---

## 15. Open questions (grill list)

1. **BrainScript grammar:** formal spec (PEG vs LALR)? Keyword set frozen when?
2. **Parallel `for each`:** worker pool size default on 32-core Studio?
3. **BrainIR stability:** semver policy before 1.0?
4. **launchd** plist for `braind` vs manual start?
5. **Skill registry:** global `~/.config/brain/agents/` vs project-local only?
6. **Emit plan:** full file vs `on_demand` fragment — CLI default?
7. **Reason type:** string v0 vs structured JSON v1?
8. **Proto breaking changes:** `buf breaking` against main?

---

## 16. References

| Resource | Location |
|----------|----------|
| BrainScript examples | `~/Projects/agent-funsies/BrainScript/` |
| Bash harness | `~/Projects/agent-funsies/harness.sh` |
| Harness learnings | `~/Projects/agent-funsies/Learnings.md` |
| ICM template | `~/Projects/icm/versions/.templates/v1/` |
| ICM example v1 | `~/Projects/icm/examples/v1/` |
| ICM harness design | `~/Projects/icm-agent/icm_harness_discussion_summary.md` |
| Proto (this repo) | `src/proto/brain/v1/harness.proto` |

---

## 17. Session meta

- **Codie/Cursor** assisted architecture; implementation expected in this repo with cloud agent help.
- **Mac Studio** timeline: end of next month — target devstral-class model for `--emit-plan` locally.
- **Next human step:** Phase 1 daemon skeleton; run `grill-me` on open questions if needed.

---

*This is the canonical handover. Update this file when architecture decisions change; keep `src/proto/` in sync.*
