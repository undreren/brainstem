# Architectural patterns & abstractions

Patterns adopted from research synthesis. **Boundary contract** is adapted from [Crabtalk](../research/repos/crabtalk.md); **process model** from [Atuin](../research/repos/atuin.md); **harness concerns** from [harness-rs](../research/repos/harness-rs.md).

---

## 1. Layer model (Crabtalk-adapted)

| Layer | Crate(s) | Owns | Must not |
|-------|----------|------|----------|
| **0 — Core** | `brain-core`, `brain-ir` | Types, traits, VM semantics, pure transforms | Network, filesystem (except via trait), tonic |
| **1 — Language** | `brain-script` | Parse, diagnose, typecheck, privilege check, lower to IR | LLM, gRPC, tool execution |
| **2 — Runtime** | `brain-runtime` | Agent loop, compile/run pipelines, gRPC *handler logic* | Bind sockets, spawn processes (delegates to `braind`) |
| **3 — Adapters** | `brain-ollama`, `brain-icm`, `brain-proto` | Provider/index/transport implementations | Agent policy, privilege rules |
| **4 — Processes** | `braind`, `brain-cli` | Lifecycle, wiring, UX, I/O initiation | Duplicate business rules |

### Boundary rules

1. **Runtime never initiates I/O** — it returns effects; `braind` executes them (tool subprocess, HTTP to Ollama).
2. **CLI never calls Ollama or runs tools** — only gRPC to `braind` (except offline `brain check` compile-only fast path).
3. **Core never imports tonic or reqwest** — keeps VM unit-testable without network.
4. **`Env` is the seam** — `RuntimeEnv` bundles `Arc<dyn LlmProvider>`, session store, tool router; constructed once per `braind` instance.

---

## 2. Process model (Atuin pattern)

```
brain (ephemeral) ──gRPC/UDS──► braind (long-lived) ──HTTP──► Ollama
                                      │
                                      ├── SQLite (sessions, memory)
                                      └── subprocess (tool scripts)
```

| Pattern | Implementation |
|---------|----------------|
| Unix domain socket default | `$XDG_RUNTIME_DIR/brain/braind.sock` |
| First-client spawn | CLI connects → ECONNREFUSED → fork `braind` → retry |
| Per-RPC timeouts | Shell-hook equivalent: CLI never blocks unbounded |
| Component event bus (mid-term) | `braind/components/` — session events, index refresh |

---

## 3. Key abstractions

### 3.1 `LlmProvider` (provider boundary)

```rust
#[async_trait]
pub trait LlmProvider: Send + Sync {
    async fn chat(&self, req: ChatRequest) -> Result<ChatResponse, LlmError>;
    async fn chat_stream(&self, req: ChatRequest) -> Result<ChatStream, LlmError>;
    fn provider_id(&self) -> &str;
}
```

- v1: `OllamaProvider` in `brain-ollama`
- Tests: `FixtureProvider` or WireMock-backed adapter in `brain-testkit`
- Future: OpenAI, Anthropic behind same trait

### 3.2 `ToolExecutor`

```rust
pub trait ToolExecutor: Send + Sync {
    async fn call(&self, ctx: &ToolContext, call: ToolCall) -> Result<ToolResult, ToolError>;
}
```

- Builtins: `brain-core::tool::builtin`
- Plugins: bash/python3 with sandbox (`timeout`, `max_output`, `workdir`)
- Frame policy enforced before dispatch: `outer_only` | `inner_only` | `all`

### 3.3 `Memory` (long-term, harness-rs shape)

```rust
pub trait Memory: Send + Sync {
    async fn store(&self, fact: MemoryFact) -> Result<(), MemoryError>;
    async fn recall(&self, query: &str, k: usize) -> Result<Vec<MemoryFact>, MemoryError>;
    async fn list(&self, since: Option<Timestamp>) -> Result<Vec<MemoryFact>, MemoryError>;
}
```

- v1: SQLite + FTS5 (`brain-core::memory::sqlite`)
- v1.1: `sqlite-vec` behind `feature = "vector"`
- `MemoryGuide` injects recall at run start; `MemorySynthesizer` writes after run

### 3.4 Compile pipeline (Starlark/CEL pattern)

```text
Source → Lex → Parse → AST
              → Resolve names
              → Typecheck
              → Privilege check  (fail = E030, cannot run)
              → Lower → BrainIR (versioned JSON)
              → [optional] Emit plan (.bs text)
```

**Analysis before execution** — `brain check` and `--no-execute` never touch VM or LLM.

### 3.5 VM host await points (Rhai pattern)

BrainScript cognition is **not** VM async. The interpreter **pauses** at host boundaries:

| Construct | Host action |
|-----------|-------------|
| `choose` | Inject forced `make_choice` tool; await LLM tool_call |
| `with Agent` | Push frame; new chat context |
| `call Tool` | Execute tool; maybe spill to `Var` |
| `escalate` | Push `EscalationFrame`; await supervisor |
| `reasoning` | Bind from tool result schema |

Single-threaded daemon loop: `VM step → host effect → resume`.

### 3.6 `RunEvent` stream (contract)

All user-visible progress flows as ordered `RunEvent` protobuf messages. CLI, tests, and session `trace.jsonl` consume the same stream.

**Pattern:** append-only event log + reducer for UI state (not ad-hoc println in runtime).

### 3.7 Mode lattice (ICM harness)

| Mode | Tools | LLM execution |
|------|-------|---------------|
| `ask` | read-only index + file tools | Q&A only |
| `plan` | + compile/emit | synthesize `.bs`, no run |
| `command` | full agent manifest | execute skills |

Enforced in `brain-runtime` before tool dispatch and LLM calls.

### 3.8 Privilege model (compile-time guardrail)

Visitor pass over typed AST:

1. `call Tool(T)` → `T ∈ agent.tools`
2. `with A` → `A ∈ agent.agents`
3. `run skill S` → `S ∈ agent.skills` or legal `on_demand`
4. `on_demand` cannot expand privileges

**Compile failure = plan cannot run.** Agents programming themselves stay bounded.

### 3.9 IDs & persistence

| Pattern | Example |
|---------|---------|
| UUIDv7 newtypes | `SessionId`, `FrameId`, `RunId` |
| SQLite WAL | concurrent session reads |
| Separate logical DBs (optional) | sessions.db vs memory.db (Atuin multi-DB pattern) |
| Session dir layout | `~/.local/state/brain/sessions/<id>/{messages.jsonl,vars/,trace.jsonl}` |

### 3.10 Error handling

| Layer | Convention |
|-------|------------|
| Libraries | `thiserror` enums, stable codes (`E001`–`E040`) |
| Binaries | `anyhow` with context |
| Diagnostics | `miette::Report` for compile errors |
| gRPC | map to `RunEvent::ERROR` + exit codes (HANDOVER §7.7) |

### 3.11 Config precedence

```text
CLI flags > BRAIN_* env > ~/.config/brain/config.toml > defaults
```

Validated at load in `brain-config`; `brain doctor` surfaces misconfig.

---

## 4. Cross-cutting patterns

| Pattern | Source | brain-cli use |
|---------|--------|---------------|
| **Library-first** | ripgrep, Helix | `brain-core` testable without bins |
| **Thin binary** | Atuin, Starship | `main.rs` = clap + client + exit code |
| **Workspace.dependencies** | All mature repos | single version table |
| **xtask** | rust-analyzer | codegen, completions, release |
| **AGENTS.md in src/** | Atuin | crate map for assistants |
| **deny.toml** | Moltis, Vector | supply chain gate |
| **Feature-gated memory vector** | MEMORY-PATTERNS | lean default CI builds |
| **Trait provider boundary** | harness-rs, OpenFang | Ollama v1, multi-provider later |
| **Snapshot + corpus tests** | Ruff, Nushell | insta + `fixtures/brainscript/` |

---

## 5. Where does my feature go?

| Feature | Crate |
|---------|-------|
| New BrainScript syntax | `brain-script::parser` + `privileges` if manifest |
| New VM opcode | `brain-ir::opcode` + `brain-core::vm` |
| New builtin tool | `brain-core::tool::builtin` |
| New LLM option | `brain-ollama` + config schema |
| New gRPC RPC | `proto/` → `brain-runtime::services` → `braind::server` |
| New CLI subcommand | `brain-cli::commands` only |
| ICM index field | `brain-icm` |
| Long-term recall | `brain-core::memory` |
| Test fixture helper | `brain-testkit` |

When unsure: **default to `brain-core` for semantics, `brain-runtime` for orchestration, never `brain-cli`.**

---

## 6. Deferred patterns (documented, not built)

| Pattern | When |
|---------|------|
| Bytecode VM + optimizer | profiling shows walker too slow |
| tree-sitter `.bs` grammar | IDE/LSP phase |
| WASM tool sandbox | OpenFang/Moltis parity |
| MCP server crate | post-v1 integrations |
| HTTP admin API | when TUI/dashboard needed |
| Component event bus | `braind` grows past ~3 services |
| Letta-style LLM-managed paging | BrainScript control flow is procedural layer |

---

## 7. Anti-patterns

| Avoid | Prefer |
|-------|--------|
| LLM calls in `brain-script` | host await in VM |
| Shared mutable statics in tests | nextest process isolation + `brain-testkit` spawner |
| Real Ollama in CI default | WireMock fixtures |
| Markdown playbook execution | BrainScript skills + `brain check` |
| 20 crates on day one | 6–8 crates until compile times hurt |
| `unwrap()` in library code | `?` + typed errors; deny `unwrap_used` in workspace lints |
