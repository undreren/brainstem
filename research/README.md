# brain-cli research index

Comparative research for bootstrapping **brain-cli** — daemon + CLI, BrainScript compiler, and dev workflow. Snapshot: June 2026.

Read top-to-bottom within each section. Skip sections until they’re relevant.

**Design doc:** [design/HANDOVER.md](../design/HANDOVER.md)

---

## 1. Start here — synthesis (3 docs)

| # | Document | Summary |
|---|----------|---------|
| 1 | [PATTERNS.md](PATTERNS.md) | Cross-cutting patterns from 10 Rust CLI/daemon projects: workspace layout, gRPC vs HTTP, tokio, SQLite, clap, tracing, release. Ends with **prioritized recommendations for brain-cli**. |
| 2 | [PARSER-PATTERNS.md](PARSER-PATTERNS.md) | Parser/interpreter patterns for the `.bs → AST → BrainIR → VM` pipeline: combinator vs hand-rolled, host integration, miette, testing. **Recommended crate choices for v1.** |
| 3 | [tools/TOOL-PATTERNS.md](tools/TOOL-PATTERNS.md) | How third-party Rust tools compose (bacon, miri, deny, nextest, sccache). **Phased tool stack** for local dev and CI. |

---

## 2. Daemon & CLI architecture

Read after §1 if you’re deciding `brain` / `braind` / crate split.

| # | Document | Summary |
|---|----------|---------|
| 4 | [repos/atuin.md](repos/atuin.md) | **Closest analog:** gRPC daemon + thin CLI, Unix socket, component/event-bus daemon, SQLite. The model brain-cli handover already chose. |
| 5 | [repos/crabtalk.md](repos/crabtalk.md) | Agent daemon with explicit **layer boundaries** (core / runtime / transport / CLI). Best “where does this feature go?” table. |
| 6 | [repos/openfang.md](repos/openfang.md) | Large-scale agent OS: kernel / runtime / api / memory split, single binary, MCP, WASM. Aspirational + cautionary scope. |
| 7 | [repos/moltis.md](repos/moltis.md) | 59-crate personal agent server — gateway, providers, tools, channels. Feature explosion reference; don’t copy crate count on day one. |
| 8 | [repos/espanso.md](repos/espanso.md) | Classic desktop daemon + CLI + dedicated IPC crate; platform split without async complexity. |
| 9 | [repos/vector.md](repos/vector.md) | Long-running daemon **ops**: validate, systemd, graceful shutdown, reload — not agent architecture. |
| 10 | [repos/rust-analyzer.md](repos/rust-analyzer.md) | Long-lived server, thin binary, fat libs, `xtask` — same “state outlives clients” model as `braind`. |
| 11 | [repos/ripgrep.md](repos/ripgrep.md) | CLI craft without a daemon: thin main, library-first, fast startup, exit codes. For `brain` UX polish. |
| 12 | [repos/starship.md](repos/starship.md) | Single-crate CLI, config schema, completions — opposite of daemon (process-per-invocation). |
| 13 | [repos/helix.md](repos/helix.md) | `helix-core` boundary: keep core free of TUI/wire deps. Maps to `brain-core` vs `brain-cli`. |

---

## 3. Agent harnesses (Rust)

Read when designing the agent loop, tools, and sessions — parallel to daemon docs.

| # | Document | Summary |
|---|----------|---------|
| 14 | [repos/harness-rs.md](repos/harness-rs.md) | Modular coding-agent harness: loop, permissions, sandbox, MCP, optional daemon. **Checklist of harness concerns.** |
| 15 | [repos/agentic-harness.md](repos/agentic-harness.md) | Tiny workspace (SDK + CLI): `doctor`, `smoke`, templates. Scope control reference. |
| 16 | [repos/nextest.md](repos/nextest.md) | Test runner for integration tests against `braind` over gRPC; `.config/nextest.toml`. |
| 17 | [repos/kitest.md](repos/kitest.md) | Custom test harness toolkit — defer until large `.bs` conformance corpus. |

---

## 4. Parsers & interpreters

Read when implementing `brain-script` (lexer, AST, privileges, BrainIR).

| # | Document | Summary |
|---|----------|---------|
| 18 | [repos/cel-rust.md](repos/cel-rust.md) | **Smallest compile→execute loop** — read first. `Program::compile` / `execute`, host `Context`. |
| 19 | [repos/starlark-rust.md](repos/starlark-rust.md) | Syntax crate separate from eval; analysis before run. Model for privilege checking. |
| 20 | [repos/rune.md](repos/rune.md) | parse → HIR → stack VM, diagnostics, mdBook. Roadmap for a real bytecode path. |
| 21 | [repos/nushell.md](repos/nushell.md) | `nu-parser` modular recursive descent + `type_check.rs`. Best open-source parser engineering. |
| 22 | [repos/winnow.md](repos/winnow.md) | Parser combinators — **likely v1 pick** for BrainScript expressions/blocks. |
| 23 | [repos/miette.md](repos/miette.md) | Diagnostic rendering for `brain check` / `brain compile`. |
| 24 | [repos/rhai.md](repos/rhai.md) | Embedded AST walker; host fn registration. Script as control layer over Rust. |
| 25 | [repos/ruff-parser.md](repos/ruff-parser.md) | Hand-written lexer/parser at scale; snapshot tests, semantic error pass. |
| 26 | [repos/boa.md](repos/boa.md) | Full lexer → AST → bytecode → GC pipeline. Roadmap, not v1 copy target. |
| 27 | [repos/chumsky.md](repos/chumsky.md) | Combinators with error recovery — alternative to winnow. |
| 28 | [repos/pest.md](repos/pest.md) | PEG grammar in `.pest` files — if grammar stabilizes early. |
| 29 | [repos/lalrpop.md](repos/lalrpop.md) | LR parser generator — expression grammars with precedence. |
| 30 | [repos/tree-sitter.md](repos/tree-sitter.md) | Incremental parsing for future IDE/LSP — defer post-v1. |

---

## 5. Dev tooling

Read when setting up Mac Studio workflow and CI. Index: [tools/CONTEXT.md](tools/CONTEXT.md).

### Daily driver (read first)

| # | Document | Summary |
|---|----------|---------|
| 31 | [tools/just.md](tools/just.md) | `justfile` recipes — `just check`, `just test`. Highest-star glue tool. |
| 32 | [tools/bacon.md](tools/bacon.md) | Background `cargo check`/test on save with TUI. Replaces archived cargo-watch. |
| 33 | [tools/cargo-binstall.md](tools/cargo-binstall.md) | Install CLI tools from prebuilt binaries in seconds. |

### Testing & correctness

| # | Document | Summary |
|---|----------|---------|
| 34 | [tools/insta.md](tools/insta.md) | Snapshot tests for BrainIR, diagnostics, CLI output. |
| 35 | [tools/proptest.md](tools/proptest.md) | Property-based tests for parser invariants. |
| 36 | [tools/cargo-llvm-cov.md](tools/cargo-llvm-cov.md) | LLVM source coverage — modern tarpaulin replacement. |
| 37 | [tools/miri.md](tools/miri.md) | MIR interpreter for UB in `unsafe` — nightly `cargo miri test`. |
| 38 | [tools/cargo-fuzz.md](tools/cargo-fuzz.md) | libFuzzer scaffolding for parser robustness. |
| 39 | [tools/cargo-mutants.md](tools/cargo-mutants.md) | Mutation testing — find weak tests (periodic CI). |
| 40 | [tools/loom.md](tools/loom.md) | Concurrency model checker — only if custom lock-free state. |
| 41 | [tools/cargo-hack.md](tools/cargo-hack.md) | Test all feature-flag combinations in workspace. |

### Supply chain & API

| # | Document | Summary |
|---|----------|---------|
| 42 | [tools/cargo-deny.md](tools/cargo-deny.md) | Licenses, advisories, banned crates, duplicates — main policy gate. |
| 43 | [tools/cargo-audit.md](tools/cargo-audit.md) | Minimal RustSec CVE scan — lighter than deny. |
| 44 | [tools/cargo-semver-checks.md](tools/cargo-semver-checks.md) | Breaking-change detection when publishing library crates. |

### Build speed & CI

| # | Document | Summary |
|---|----------|---------|
| 45 | [tools/sccache.md](tools/sccache.md) | Shared compiler cache for CI / teams. |
| 46 | [tools/mold.md](tools/mold.md) | Fast linker — big win on large Linux release builds. |
| 47 | [tools/cargo-chef.md](tools/cargo-chef.md) | Docker layer caching for dependency compile. |
| 48 | [tools/cross.md](tools/cross.md) | Cross-compile/test in Docker — defer until non-macOS targets. |

### Debug & hygiene

| # | Document | Summary |
|---|----------|---------|
| 49 | [tools/cargo-expand.md](tools/cargo-expand.md) | Expand macros — tonic/clap/proc-macro debugging. |
| 50 | [tools/tokio-console.md](tools/tokio-console.md) | Live async task debugger for stuck `braind` awaits. |
| 51 | [tools/typos.md](tools/typos.md) | Spell checker for docs and source. |
| 52 | [tools/taplo.md](tools/taplo.md) | Format/lint TOML (`Cargo.toml`, `deny.toml`). |
| 53 | [tools/watchexec.md](tools/watchexec.md) | Generic file watcher — proto regen, non-cargo jobs. |

---

## 6. Agent navigation (ICM)

| Document | Summary |
|----------|---------|
| [CONTEXT.md](CONTEXT.md) | ICM index for this research area — folder structure, Areas, machine-oriented links. |
| [tools/CONTEXT.md](tools/CONTEXT.md) | ICM index for the tools subfolder. |

---

## Short path (if you only have an hour)

1. [PATTERNS.md](PATTERNS.md)  
2. [PARSER-PATTERNS.md](PARSER-PATTERNS.md)  
3. [tools/TOOL-PATTERNS.md](tools/TOOL-PATTERNS.md)  
4. [repos/atuin.md](repos/atuin.md)  
5. [repos/crabtalk.md](repos/crabtalk.md)  
6. [repos/cel-rust.md](repos/cel-rust.md)  
7. [repos/winnow.md](repos/winnow.md) + [repos/miette.md](repos/miette.md)  
8. [tools/just.md](tools/just.md) + [tools/bacon.md](tools/bacon.md) + [tools/miri.md](tools/miri.md)

Then branch into harness, tooling, or deep dives as needed.
