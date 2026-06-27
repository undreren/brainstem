# Dependencies

Runtime crates, build dependencies, and dev/CI tools for the brainstem flow. Versions live in `src/Cargo.toml` `[workspace.dependencies]` — this document is the **rationale and inventory**.

**Policy:** `cargo-deny` gate before adding deps; prefer crates already proven in [research/PATTERNS.md](../research/PATTERNS.md) survey set.

---

## Workspace `[workspace.dependencies]` — runtime

### Async & IPC

| Crate | Used by | Role |
|-------|---------|------|
| **tokio** | `braind`, `brain-runtime`, `brain-ollama` | Multi-thread runtime for daemon; `full` or selective features |
| **tonic** | `brain-proto`, `braind`, `brainstem`, `brain-testkit` | gRPC server/client, streaming |
| **prost** | `brain-proto` | Protobuf codegen |
| **prost-types** | `brain-proto` | Timestamp, Any, etc. |
| **tokio-stream** | `brain-runtime`, `braind` | Stream adapters for RunEvent |
| **async-trait** | `brain-core`, `brain-ollama` | `LlmProvider`, `ToolExecutor`, `Memory` |
| **futures** | streaming glue | Stream combinators |
| **hyper** | tonic transitive | HTTP/2 under gRPC |
| **tower** | `braind` | middleware (timeout, trace) |
| **tonic-health** | `braind` | gRPC health checks |

### CLI & UX

| Crate | Used by | Role |
|-------|---------|------|
| **clap** 4 + `derive`, `env` | `brainstem` | Args, subcommands, env overrides |
| **clap_complete** | `xtask` | Shell completions generation |
| **rustyline** | `brainstem` | `brain chat` REPL |
| **indicatif** | `brainstem` | Progress for long runs (optional) |
| **owo-colors** or **anstream** | `brainstem` | stderr styling (ripgrep/Starship pattern) |

### Serialization & config

| Crate | Used by | Role |
|-------|---------|------|
| **serde** + **serde_json** | all libs | BrainIR, session logs, tool I/O |
| **toml** | `brain-config` | `~/.config/brain/config.toml` |
| **config** | `brain-config` | layered config (file + env) |
| **schemars** | `brain-core::tool` | tool JSON Schema for Ollama |
| **directories** | `brain-config` | XDG paths |

### Errors & diagnostics

| Crate | Used by | Role |
|-------|---------|------|
| **thiserror** | all library crates | typed errors |
| **anyhow** | `brainstem`, `braind`, `xtask` | binary error context |
| **miette** | `brain-script` | `brain check` / compile diagnostics |
| **color-eyre** | optional in bins | fancy panic traces (dev only) |

### BrainScript pipeline

| Crate | Used by | Role |
|-------|---------|------|
| **winnow** | `brain-script` | parser combinators (v1 pick) |
| **logos** | optional `brain-script` | lexer codegen if hand-rolled lexer grows |

*Alternative:* **chumsky** instead of winnow if error recovery becomes priority over speed.

### LLM (Ollama v1)

| Crate | Used by | Role |
|-------|---------|------|
| **reqwest** | `brain-ollama` | HTTP client (`json`, `stream`) |
| **eventsource-stream** or **reqwest-eventsource** | `brain-ollama` | SSE parsing |

### Persistence & memory

| Crate | Used by | Role |
|-------|---------|------|
| **rusqlite** | `brain-core` | sessions, vars, memory (bundled, WAL) |
| **sqlx** | alternative | if async DB pool preferred (Atuin uses sqlx) |
| **sqlite-vec** | `brain-core` (`feature = "vector"`) | semantic recall v1.1 |
| **uuid** | `brain-core` | UUIDv7 session/frame IDs |

*Recommendation:* start **rusqlite** (sync, simpler); migrate hot paths to sqlx only if profiling demands.

### Observability

| Crate | Used by | Role |
|-------|---------|------|
| **tracing** | all async crates | structured logs |
| **tracing-subscriber** | `braind`, `brainstem` | `env-filter`, optional `json` feature |

### Utilities

| Crate | Used by | Role |
|-------|---------|------|
| **bytes** | tonic, ollama stream | buffer types |
| **time** or **chrono** | session logs | timestamps (prefer `time` for new code) |
| **regex** | tools, ICM index | bounded use |
| **glob** | tool grounding paths | workdir-relative globs |
| **sha2** | optional | content hashes for BrainIR cache |

---

## Build dependencies

| Crate | Used by | Role |
|-------|---------|------|
| **tonic-build** | `brain-proto/build.rs` | gRPC codegen |
| **prost-build** | `brain-proto/build.rs` | message codegen |
| **protox** | optional | proto compile without `protoc` (Atuin pattern) |

**External:** `buf` CLI for `buf lint` / `buf breaking` in CI (proto in `src/proto/`).

---

## Dev-dependencies (workspace)

| Crate | Used by | Role |
|-------|---------|------|
| **insta** | `brain-script`, `brain-core`, CLI tests | snapshot IR, diagnostics, stdout |
| **wiremock** | `brain-testkit`, integration tests | fake Ollama `/api/chat` |
| **mockito** | alternative to wiremock | lighter HTTP mock |
| **tempfile** | all integration tests | isolated workdirs |
| **assert_cmd** | CLI tests | invoke `brain` binary |
| **predicates** | CLI tests | stdout/stderr assertions |
| **serial_test** | daemon tests | single braind when needed |
| **rstest** | parametrized parser tests | `.bs` corpus cases |
| **proptest** | `brain-script` | parser invariants, round-trip |
| **pretty_assertions** | diffs | better test failures |

---

## Dev tools (not Cargo deps)

Installed via **cargo-binstall** or `rustup component`. See [research/tools/TOOL-PATTERNS.md](../research/tools/TOOL-PATTERNS.md).

### Day one

| Tool | Role |
|------|------|
| **just** | `just check`, `just test`, `just deny` |
| **taplo** | format/lint TOML |
| **typos** | spell-check docs and diagnostics |
| **cargo-binstall** | fast tool installs |

### When code lands

| Tool | Role |
|------|------|
| **cargo-nextest** | integration test isolation |
| **bacon** | save-triggered `cargo check` |
| **insta** CLI | `cargo insta review` |

### Before release / collaborators

| Tool | Role |
|------|------|
| **cargo-deny** | licenses, advisories, bans |
| **cargo-llvm-cov** | coverage on parser + privileges |
| **cargo-semver-checks** | if publishing `brain-proto` |

### Optional / situational

| Tool | When |
|------|------|
| **miri** | `unsafe` in var store or sqlite glue |
| **cargo-fuzz** | parser robustness |
| **cargo-mutants** | periodic mutation testing |
| **loom** | only if custom lock-free session state |
| **tokio-console** | debug stuck `braind` awaits |
| **sccache** + **mold** | CI build speed (Linux) |
| **watchexec** | proto regen watch |
| **cargo-hack** | feature matrix (`vector`, `tcp-debug`) |
| **cargo-expand** | macro debugging (tonic/clap) |
| **cross** | non-macOS targets (defer) |

---

## Feature flags (workspace conventions)

| Crate | Feature | Default | Purpose |
|-------|---------|---------|---------|
| `brain-core` | `vector` | off | sqlite-vec memory |
| `brain-core` | `memory-synth` | on | post-run synthesizer hook |
| `braind` | `tcp-debug` | off | `127.0.0.1:7357` listener |
| `brain-ollama` | `live-tests` | off | real Ollama in tests |
| `brain-testkit` | — | — | always dev-only |

---

## Dependency boundaries (forbid)

| From | Must not depend on |
|------|-------------------|
| `brain-core` | `tonic`, `reqwest`, `clap` |
| `brain-script` | `tokio`, `tonic`, `reqwest` |
| `brain-proto` | `brain-core`, `brain-runtime` |
| `brainstem` | `brain-script` directly (go through gRPC or shared compile API in runtime only for `doctor`) |

CLI calls `CompileService` over gRPC for compile paths; local `brain check` may link `brain-script` only if we accept offline compile without daemon — **decision:** `brain check` works offline via direct `brain-script` link in CLI for fast CI; daemon path for `brain run`.

---

## Example workspace dependency block (skeleton)

```toml
[workspace.dependencies]
tokio = { version = "1", features = ["rt-multi-thread", "macros", "net", "io-util", "process", "signal", "time"] }
tonic = "0.14"
prost = "0.14"
async-trait = "0.1"
clap = { version = "4", features = ["derive", "env"] }
serde = { version = "1", features = ["derive"] }
serde_json = "1"
thiserror = "2"
anyhow = "1"
tracing = "0.1"
tracing-subscriber = { version = "0.3", features = ["env-filter"] }
miette = { version = "7", features = ["fancy"] }
winnow = "0.7"
reqwest = { version = "0.12", default-features = false, features = ["json", "rustls-tls", "stream"] }
rusqlite = { version = "0.32", features = ["bundled", "backup"] }
uuid = { version = "1", features = ["v7", "serde"] }
directories = "6"
wiremock = "0.6"
insta = { version = "1", features = ["json"] }
tempfile = "3"
```

Pin exact versions when workspace is created; run `cargo deny check` before merging.
