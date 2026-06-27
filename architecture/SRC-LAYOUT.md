# Proposed `src/` workspace layout

Target Cargo workspace for brainstem. Migrates from the bootstrap single-crate `brain_core` to the structure below before Phase 1 ships.

**Principles:** thin binaries, fat libraries, Crabtalk-style layer rules, Atuin-style gRPC daemon, harness-rs concern decomposition without 59 crates.

---

## Top-level tree

```text
src/
├── Cargo.toml                    # [workspace] root; members = crates/*, xtask
├── rust-toolchain.toml           # MSRV pin (1.85+; 1.96 when edition 2024)
├── AGENTS.md                     # Crate map for assistants (Atuin pattern)
├── justfile                      # just check | test | deny | cov
├── .config/
│   ├── nextest.toml              # ci / local / golden profiles
│   └── deny.toml                 # license + advisory policy
├── proto/
│   └── brain/
│       └── v1/
│           └── harness.proto     # source of truth (already exists)
├── xtask/
│   ├── Cargo.toml
│   └── src/
│       ├── main.rs               # xtask entry
│       ├── codegen.rs            # proto regen, completions
│       └── dist.rs               # cargo-dist hooks (later)
├── crates/
│   ├── brain-proto/
│   ├── brain-config/
│   ├── brain-script/
│   ├── brain-ir/                 # optional Phase 2 split from brain-script
│   ├── brain-core/
│   ├── brain-runtime/
│   ├── brain-ollama/
│   ├── brain-icm/
│   ├── brain-testkit/
│   ├── braind/
│   └── brainstem/
└── tests/                        # workspace integration tests (harness = false where needed)
    ├── common/
    ├── unit/                     # thin re-exports; most unit tests stay in crates
    ├── contract/                 # proto round-trip, RunEvent golden jsonl
    ├── integration/              # gRPC ↔ braind ↔ wiremock Ollama
    ├── use_cases/                # continuation tree (Layer 3a)
    └── fixtures/
        ├── brainscript/          # .bs corpus (must-parse / must-fail)
        ├── brainir/              # expected IR JSON
        ├── compile_errors/       # .bs + expected E0xx codes
        ├── ollama/               # recorded /api/chat sequences (WireMock)
        ├── grpc/                 # expected RunEvent streams (.jsonl)
        ├── workdirs/             # ICM mini-repos for router tests
        └── golden/               # project / actual / golden trees (Layer 3b)
```

---

## Crate dependency graph

```text
brainstem ──────► brain-proto, brain-config
braind ─────────► brain-proto, brain-config, brain-runtime
brain-runtime ──► brain-core, brain-script, brain-ollama, brain-icm
brain-core ─────► brain-ir (or brain-script), brain-config
brain-script ───► brain-ir (types only)
brain-ollama ───► brain-core (LlmProvider trait)
brain-icm ──────► (minimal: markdown parse, no daemon)
brain-testkit ──► brain-proto, wiremock, tempfile (dev-only consumers)
brain-proto ────► (prost/tonic generated only)
brain-config ───► serde, directories
```

**Rule:** `brainstem` and `braind` are wiring only. No business logic beyond arg parsing, transport, and lifecycle.

---

## Crate details

### `brain-proto`

```text
crates/brain-proto/
├── Cargo.toml
├── build.rs                      # tonic-build / protox
└── src/
    ├── lib.rs                    # re-export brain.v1
    ├── client.rs                 # Channel helpers (UDS path → Endpoint)
    └── server.rs                 # Server builder helpers
```

Generated `brain.v1` types + thin transport helpers. No session logic.

---

### `brain-config`

```text
crates/brain-config/
└── src/
    ├── lib.rs
    ├── schema.rs                 # ~/.config/brain/config.toml
    ├── paths.rs                  # XDG socket, state, session dirs
    └── env.rs                    # BRAIN_* overlay
```

Shared by CLI and daemon. `brain config validate` / `brain doctor` read this crate.

---

### `brain-script`

Lexer, parser, analysis, BrainIR lowering. No HTTP, no gRPC, no Ollama.

```text
crates/brain-script/
└── src/
    ├── lib.rs
    ├── lexer.rs                  # hand-rolled Token enum (Ruff/Nushell pattern)
    ├── parser/
    │   ├── mod.rs
    │   ├── expr.rs               # winnow combinators
    │   ├── item.rs               # agent, tool, skill blocks
    │   └── stmt.rs               # when, call, with, run, choose, …
    ├── ast.rs
    ├── span.rs                   # Span on every node
    ├── diagnostics.rs            # miette Report + stable E0xx codes
    ├── resolve.rs                # name resolution (agents, tools, skills)
    ├── typecheck.rs
    ├── privileges.rs             # compile-time manifest checks (HANDOVER §4.2)
    ├── lower.rs                  # Typed AST → BrainIR
    └── emit_plan.rs              # human-readable .bs synthesis output
```

---

### `brain-ir` (optional split, Phase 2+)

```text
crates/brain-ir/
└── src/
    ├── lib.rs
    ├── version.rs                # brain_ir_version = "1"
    ├── program.rs                # stable JSON schema types
    └── opcode.rs                 # VM opcode enum + serde
```

Split when IR types are imported by `brain-core`, `brain-testkit`, and tests without pulling the parser.

---

### `brain-core`

Domain types, VM, session state, tools, memory traits. **No transport, no tonic.**

```text
crates/brain-core/
└── src/
    ├── lib.rs
    ├── error.rs                  # thiserror enums
    ├── ids.rs                    # SessionId, FrameId (UUIDv7 newtypes)
    ├── traits/
    │   ├── llm.rs                # LlmProvider async trait
    │   ├── tool.rs               # ToolExecutor
    │   └── memory.rs             # Memory, EmbeddingProvider (harness-rs shape)
    ├── session/
    │   ├── mod.rs
    │   ├── store.rs              # SQLite WAL
    │   └── messages.rs           # messages.jsonl assembly
    ├── frame/
    │   ├── mod.rs
    │   ├── stack.rs
    │   └── context.rs            # per-with model, system, tools
    ├── var/
    │   ├── mod.rs
    │   ├── store.rs
    │   └── spill.rs              # spill_threshold_bytes
    ├── escalation/
    │   ├── mod.rs
    │   └── stack.rs              # EscalationFrame, Resolution
    ├── vm/
    │   ├── mod.rs
    │   ├── interpreter.rs        # AST walker v1; bytecode later
    │   ├── host.rs               # choose, make_choice, reasoning inject
    │   └── op.rs                 # opcode dispatch
    ├── tool/
    │   ├── mod.rs
    │   ├── builtin.rs            # alloc_var, set_var, for_each, …
    │   ├── plugin.rs             # bash/python3 script tools
    │   ├── router.rs             # frame policy: outer_only | inner_only
    │   └── sandbox.rs            # timeout, max bytes, workdir
    ├── event/
    │   ├── mod.rs
    │   └── run_event.rs          # maps to proto RunEvent
    ├── mode/
    │   └── lattice.rs            # ask | plan | command
    └── memory/
        ├── mod.rs
        ├── sqlite.rs             # episodic + FTS5
        ├── vector.rs             # sqlite-vec (feature = "vector")
        ├── synthesize.rs         # post-run MemorySynthesizer
        ├── guide.rs              # recall → context injection
        └── fusion.rs             # RRF hybrid (v1.1)
```

---

### `brain-runtime`

Agent loop orchestration — **responds to events, does not own sockets** (Crabtalk Layer 2).

```text
crates/brain-runtime/
└── src/
    ├── lib.rs
    ├── env.rs                    # RuntimeEnv: providers + stores + tool router seam
    ├── agent_loop.rs             # LLM turn ↔ tool ↔ VM step
    ├── compile_pipeline.rs       # parse → check → lower → optional emit
    ├── run_pipeline.rs           # load IR → VM → stream RunEvents
    ├── chat_loop.rs              # interactive bidi semantics
    └── services/                 # gRPC handler bodies (called from braind)
        ├── daemon.rs
        ├── session.rs
        ├── compile.rs
        ├── run.rs
        └── stream.rs
```

---

### `brain-ollama`

v1 sole `LlmProvider` implementation.

```text
crates/brain-ollama/
└── src/
    ├── lib.rs
    ├── provider.rs               # impl LlmProvider
    ├── chat.rs                   # POST /api/chat mapping
    ├── stream.rs                 # SSE chunk parser
    ├── tools.rs                  # tools[] JSON Schema serialization
    └── health.rs                 # ping, list models (doctor)
```

---

### `brain-icm` (Phase 2+)

```text
crates/brain-icm/
└── src/
    ├── lib.rs
    ├── context_md.rs             # parse CONTEXT.md → routing JSON
    ├── agents_md.rs              # AGENTS.md bootstrap hints
    ├── index.rs                  # compiled index artifact
    └── score.rs                  # pick_area / pick_playbook scoring
```

---

### `brain-testkit`

Shared test infrastructure — **not shipped**.

```text
crates/brain-testkit/
└── src/
    ├── lib.rs
    ├── braind.rs                 # spawn braind on random UDS, teardown
    ├── grpc_client.rs            # tonic test client
    ├── ollama_mock.rs            # WireMock mount from fixtures/ollama/
    ├── workdir.rs                # copy fixture tree to temp
    ├── diff.rs                   # disk tree diff (golden tests)
    ├── events.rs                 # collect RunEvent stream → assert
    └── use_case.rs               # ancestor replay runner (Layer 3a)
```

---

### `braind` (binary)

```text
crates/braind/
├── Cargo.toml
└── src/
    ├── main.rs
    ├── server.rs                 # tonic Server on UDS (+ optional TCP debug)
    ├── lifecycle.rs              # start, graceful shutdown, hot-reload config
    ├── auto_start.rs             # socket missing → fork (Atuin pattern)
    └── components/               # mid-term: event bus (Atuin daemon components)
        └── mod.rs
```

---

### `brainstem` (crate → `brain` binary)

```text
crates/brainstem/               # [[bin]] name = "brain"
├── Cargo.toml
└── src/
    ├── main.rs
    ├── cli.rs                    # clap 4 derive root
    ├── client.rs                 # gRPC client + auto_start daemon
    ├── commands/
    │   ├── mod.rs
    │   ├── daemon.rs
    │   ├── prompt.rs
    │   ├── run.rs
    │   ├── check.rs
    │   ├── compile.rs
    │   ├── chat.rs
    │   ├── session.rs
    │   ├── config.rs
    │   ├── doctor.rs
    │   └── version.rs
    └── output/
        ├── mod.rs
        ├── text.rs               # human RunEvent formatting
        ├── json.rs
        └── diagnostics.rs        # miette to stderr
```

---

## Workspace `tests/` layout

Integration tests live at workspace root (not inside `brainstem` bin crate).

```text
tests/
├── common/
│   └── mod.rs
├── contract/
│   └── proto_roundtrip.rs
├── integration/
│   ├── daemon_health.rs
│   └── run_weekend_mock_llm.rs
├── use_cases/
│   ├── mod.rs                    # UseCaseRunner, tree registry
│   ├── uc_001_prompt_emit_plan.rs
│   ├── uc_002_check_agent_file.rs
│   └── uc_003_run_deterministic_skill.rs
└── fixtures/
    └── …                         # see TESTING.md
```

Use `cargo nextest` with profiles: `default` (Layers 1–3a), `golden` (Layer 3b, on-demand), `live` (`BRAIN_LIVE_OLLAMA=1`).

---

## Phase rollout

| Phase | Crates to add |
|-------|----------------|
| **0 → 1** | Split workspace; `brain-proto`, `brain-config`, `braind`, `brainstem`, `brain-ollama` skeleton |
| **2** | `brain-script`, `brain-runtime` compile path, `brain-testkit` |
| **3** | `brain-core` VM + tools; integration tests |
| **4** | Cognition (`choose`, `with`); use-case tree |
| **5–6** | Escalation, emit-plan |
| **7** | `chat_loop` in runtime + rustyline in CLI |
| **8** | `brain-icm`; optional `brain-ir` split |
| **v1.1** | `memory::vector` feature, `brain memory` CLI |

---

## Anti-patterns (do not create yet)

| Temptation | Why defer |
|------------|-----------|
| `brain-gateway` (HTTP dashboard) | gRPC + CLI sufficient for v1 |
| `brain-mcp` | post-v1 |
| Per-tool workspace crates | single `brain-core::tool` until count hurts |
| `apps/` folder | only `brain` + `braind` bins in v1 |
