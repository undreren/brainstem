# brainstem research index

Comparative research for bootstrapping **brainstem** — daemon + CLI, BrainScript compiler, and dev workflow. Snapshot: June 2026.

Read top-to-bottom within each section. Skip sections until they’re relevant.

**Design doc:** [design/HANDOVER.md](../design/HANDOVER.md)

---

## 1. Start here — synthesis (4 docs)

| # | Document | Summary |
|---|----------|---------|
| 1 | [PATTERNS.md](PATTERNS.md) | Cross-cutting patterns from 10 Rust CLI/daemon projects: workspace layout, gRPC vs HTTP, tokio, SQLite, clap, tracing, release. Ends with **prioritized recommendations for brainstem**. |
| 2 | [PARSER-PATTERNS.md](PARSER-PATTERNS.md) | Parser/interpreter patterns for the `.bs → AST → BrainIR → VM` pipeline: combinator vs hand-rolled, host integration, miette, testing. **Recommended crate choices for v1.** |
| 3 | [tools/TOOL-PATTERNS.md](tools/TOOL-PATTERNS.md) | How third-party Rust tools compose (bacon, miri, deny, nextest, sccache). **Phased tool stack** for local dev and CI. |
| 4 | [MEMORY-PATTERNS.md](MEMORY-PATTERNS.md) | Long-term agent memory: taxonomy, RAG/hybrid retrieval, Mem0/Zep/Letta/LangMem/Cognee, Rust crates (sqlite-vec, rig, fastembed), nexo-rs/harness-rs patterns. **Prioritized memory roadmap for brainstem.** |

### Whitepapers (agent memory)

| # | PDF | Summary | Topic |
|---|-----|---------|-------|
| W1 | [memgpt.pdf](whitepapers/memgpt.pdf) | [memgpt.md](whitepapers/memgpt.md) | MemGPT — OS-style virtual context / paging |
| W2 | [zep-graphiti.pdf](whitepapers/zep-graphiti.pdf) | [zep-graphiti.md](whitepapers/zep-graphiti.md) | Zep/Graphiti — bi-temporal knowledge graph memory |
| W3 | [mem0.pdf](whitepapers/mem0.pdf) | [mem0.md](whitepapers/mem0.md) | Mem0 — incremental fact extraction + consolidation |
| W4 | [cognee-kg-llm.pdf](whitepapers/cognee-kg-llm.pdf) | [cognee-kg-llm.md](whitepapers/cognee-kg-llm.md) | Cognee — tuning the KG↔LLM interface |

---

## 2. Daemon & CLI architecture

Read after §1 if you’re deciding `brain` / `braind` / crate split.

| # | Document | Summary |
|---|----------|---------|
| 4 | [repos/atuin.md](repos/atuin.md) | **Closest analog:** gRPC daemon + thin CLI, Unix socket, component/event-bus daemon, SQLite. The model brainstem handover already chose. |
| 5 | [repos/crabtalk.md](repos/crabtalk.md) | Agent daemon with explicit **layer boundaries** (core / runtime / transport / CLI). Best “where does this feature go?” table. |
| 6 | [repos/openfang.md](repos/openfang.md) | Large-scale agent OS: kernel / runtime / api / memory split, single binary, MCP, WASM. Aspirational + cautionary scope. |
| 7 | [repos/moltis.md](repos/moltis.md) | 59-crate personal agent server — gateway, providers, tools, channels. Feature explosion reference; don’t copy crate count on day one. |
| 8 | [repos/espanso.md](repos/espanso.md) | Classic desktop daemon + CLI + dedicated IPC crate; platform split without async complexity. |
| 9 | [repos/vector.md](repos/vector.md) | Long-running daemon **ops**: validate, systemd, graceful shutdown, reload — not agent architecture. |
| 10 | [repos/rust-analyzer.md](repos/rust-analyzer.md) | Long-lived server, thin binary, fat libs, `xtask` — same “state outlives clients” model as `braind`. |
| 11 | [repos/ripgrep.md](repos/ripgrep.md) | CLI craft without a daemon: thin main, library-first, fast startup, exit codes. For `brain` UX polish. |
| 12 | [repos/starship.md](repos/starship.md) | Single-crate CLI, config schema, completions — opposite of daemon (process-per-invocation). |
| 13 | [repos/helix.md](repos/helix.md) | `helix-core` boundary: keep core free of TUI/wire deps. Maps to `brain-core` vs `brainstem`. |

---

## 3. Agent harnesses (Rust)

Read when designing the agent loop, tools, and sessions — parallel to daemon docs.

| # | Document | Summary |
|---|----------|---------|
| 15 | [repos/harness-rs.md](repos/harness-rs.md) | Modular coding-agent harness: loop, permissions, sandbox, MCP, optional daemon. **Checklist of harness concerns.** Memory trait + synthesizer — read with [MEMORY-PATTERNS.md](MEMORY-PATTERNS.md). |
| 16 | [repos/agentic-harness.md](repos/agentic-harness.md) | Tiny workspace (SDK + CLI): `doctor`, `smoke`, templates. Scope control reference. |
| 17 | [repos/nextest.md](repos/nextest.md) | Test runner for integration tests against `braind` over gRPC; `.config/nextest.toml`. |
| 18 | [repos/kitest.md](repos/kitest.md) | Custom test harness toolkit — defer until large `.bs` conformance corpus. |

---

## 4. Parsers & interpreters

Read when implementing `brain-script` (lexer, AST, privileges, BrainIR).

| # | Document | Summary |
|---|----------|---------|
| 19 | [repos/cel-rust.md](repos/cel-rust.md) | **Smallest compile→execute loop** — read first. `Program::compile` / `execute`, host `Context`. |
| 20 | [repos/starlark-rust.md](repos/starlark-rust.md) | Syntax crate separate from eval; analysis before run. Model for privilege checking. |
| 21 | [repos/rune.md](repos/rune.md) | parse → HIR → stack VM, diagnostics, mdBook. Roadmap for a real bytecode path. |
| 22 | [repos/nushell.md](repos/nushell.md) | `nu-parser` modular recursive descent + `type_check.rs`. Best open-source parser engineering. |
| 23 | [repos/winnow.md](repos/winnow.md) | Parser combinators — **likely v1 pick** for BrainScript expressions/blocks. |
| 24 | [repos/miette.md](repos/miette.md) | Diagnostic rendering for `brain check` / `brain compile`. |
| 25 | [repos/rhai.md](repos/rhai.md) | Embedded AST walker; host fn registration. Script as control layer over Rust. |
| 26 | [repos/ruff-parser.md](repos/ruff-parser.md) | Hand-written lexer/parser at scale; snapshot tests, semantic error pass. |
| 27 | [repos/boa.md](repos/boa.md) | Full lexer → AST → bytecode → GC pipeline. Roadmap, not v1 copy target. |
| 28 | [repos/chumsky.md](repos/chumsky.md) | Combinators with error recovery — alternative to winnow. |
| 29 | [repos/pest.md](repos/pest.md) | PEG grammar in `.pest` files — if grammar stabilizes early. |
| 30 | [repos/lalrpop.md](repos/lalrpop.md) | LR parser generator — expression grammars with precedence. |
| 31 | [repos/tree-sitter.md](repos/tree-sitter.md) | Incremental parsing for future IDE/LSP — defer post-v1. |

---

## 5. DSL language specifications

Read when designing BrainScript surface syntax and writing a formal language spec. Index: [language_specs/CONTEXT.md](language_specs/CONTEXT.md).

| # | Document | Summary |
|---|----------|---------|
| 32 | [language_specs/cel.md](language_specs/cel.md) | Expression-only DSL: grammar + precedence table, protobuf AST, gradual typing. **Smallest spec to copy.** |
| 33 | [language_specs/starlark.md](language_specs/starlark.md) | Embedded config DSL: prose-first spec, host builtins, grammar appendix. |
| 34 | [language_specs/hcl.md](language_specs/hcl.md) | Layered spec: syntax-agnostic model + structural/expression/template sub-languages. |
| 35 | [language_specs/cue.md](language_specs/cue.md) | Constraint language: Go-style EBNF, lattice semantics, unification. |
| 36 | [language_specs/rego.md](language_specs/rego.md) | Declarative policy over JSON: Datalog-style rules, docs-as-spec. |
| 37 | [language_specs/jsonnet.md](language_specs/jsonnet.md) | Functional JSON: operational semantics, object inheritance (`+`). |

---

## 6. Dev tooling

Read when setting up Mac Studio workflow and CI. Index: [tools/CONTEXT.md](tools/CONTEXT.md).

### Daily driver (read first)

| # | Document | Summary |
|---|----------|---------|
| 32 | [tools/just.md](tools/just.md) | `justfile` recipes — `just check`, `just test`. Highest-star glue tool. |
| 33 | [tools/bacon.md](tools/bacon.md) | Background `cargo check`/test on save with TUI. Replaces archived cargo-watch. |
| 34 | [tools/cargo-binstall.md](tools/cargo-binstall.md) | Install CLI tools from prebuilt binaries in seconds. |

### Testing & correctness

| # | Document | Summary |
|---|----------|---------|
| 37 | [tools/insta.md](tools/insta.md) | Snapshot tests for BrainIR, diagnostics, CLI output. |
| 38 | [tools/proptest.md](tools/proptest.md) | Property-based tests for parser invariants. |
| 39 | [tools/cargo-llvm-cov.md](tools/cargo-llvm-cov.md) | LLVM source coverage — modern tarpaulin replacement. |
| 40 | [tools/miri.md](tools/miri.md) | MIR interpreter for UB in `unsafe` — nightly `cargo miri test`. |
| 41 | [tools/cargo-fuzz.md](tools/cargo-fuzz.md) | libFuzzer scaffolding for parser robustness. |
| 42 | [tools/cargo-mutants.md](tools/cargo-mutants.md) | Mutation testing — find weak tests (periodic CI). |
| 43 | [tools/loom.md](tools/loom.md) | Concurrency model checker — only if custom lock-free state. |
| 44 | [tools/cargo-hack.md](tools/cargo-hack.md) | Test all feature-flag combinations in workspace. |

### Supply chain & API

| # | Document | Summary |
|---|----------|---------|
| 45 | [tools/cargo-deny.md](tools/cargo-deny.md) | Licenses, advisories, banned crates, duplicates — main policy gate. |
| 46 | [tools/cargo-audit.md](tools/cargo-audit.md) | Minimal RustSec CVE scan — lighter than deny. |
| 47 | [tools/cargo-semver-checks.md](tools/cargo-semver-checks.md) | Breaking-change detection when publishing library crates. |

### Build speed & CI

| # | Document | Summary |
|---|----------|---------|
| 48 | [tools/sccache.md](tools/sccache.md) | Shared compiler cache for CI / teams. |
| 49 | [tools/mold.md](tools/mold.md) | Fast linker — big win on large Linux release builds. |
| 50 | [tools/cargo-chef.md](tools/cargo-chef.md) | Docker layer caching for dependency compile. |
| 51 | [tools/cross.md](tools/cross.md) | Cross-compile/test in Docker — defer until non-macOS targets. |

### Debug & hygiene

| # | Document | Summary |
|---|----------|---------|
| 52 | [tools/cargo-expand.md](tools/cargo-expand.md) | Expand macros — tonic/clap/proc-macro debugging. |
| 53 | [tools/tokio-console.md](tools/tokio-console.md) | Live async task debugger for stuck `braind` awaits. |
| 54 | [tools/typos.md](tools/typos.md) | Spell checker for docs and source. |
| 55 | [tools/taplo.md](tools/taplo.md) | Format/lint TOML (`Cargo.toml`, `deny.toml`). |
| 56 | [tools/watchexec.md](tools/watchexec.md) | Generic file watcher — proto regen, non-cargo jobs. |

---

## 7. Agent navigation (ICM)

| Document | Summary |
|----------|---------|
| [CONTEXT.md](CONTEXT.md) | ICM index for this research area — folder structure, Areas, machine-oriented links. |
| [tools/CONTEXT.md](tools/CONTEXT.md) | ICM index for the tools subfolder. |

---

## Short path (if you only have an hour)

1. [PATTERNS.md](PATTERNS.md)  
2. [PARSER-PATTERNS.md](PARSER-PATTERNS.md)  
3. [MEMORY-PATTERNS.md](MEMORY-PATTERNS.md)  
4. [tools/TOOL-PATTERNS.md](tools/TOOL-PATTERNS.md)  
5. [repos/atuin.md](repos/atuin.md)  
5. [repos/crabtalk.md](repos/crabtalk.md)  
6. [repos/cel-rust.md](repos/cel-rust.md)  
7. [repos/winnow.md](repos/winnow.md) + [repos/miette.md](repos/miette.md)  
8. [tools/just.md](tools/just.md) + [tools/bacon.md](tools/bacon.md) + [tools/miri.md](tools/miri.md)

Then branch into harness, tooling, or deep dives as needed.
