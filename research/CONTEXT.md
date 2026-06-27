# Research

Comparative study of high-profile Rust CLI/daemon projects, Rust harness frameworks, and Rust parsers/interpreters. Written to inform **brainstem** bootstrap decisions (see [design/HANDOVER.md](../design/HANDOVER.md)).

Research snapshot: **June 2026**. Every listed repo had merges within roughly the last three months at time of writing.

## Folder structure

```text
research/
├── CONTEXT.md
├── README.md
├── PATTERNS.md
├── PARSER-PATTERNS.md
├── MEMORY-PATTERNS.md
├── language_specs/
├── whitepapers/
├── repos/
└── tools/
```

## Contents

| Path | Description |
|------|-------------|
| [README.md](README.md) | **Human index** — reading order and summaries for all research docs. |
| [PATTERNS.md](PATTERNS.md) | Cross-project patterns for CLI/daemon architecture. |
| [PARSER-PATTERNS.md](PARSER-PATTERNS.md) | Cross-project patterns for parsers, interpreters, BrainScript compile pipeline. |
| [MEMORY-PATTERNS.md](MEMORY-PATTERNS.md) | Agent long-term memory: theory, RAG, platforms, Rust crates, brainstem roadmap. |
| [whitepapers/](whitepapers/) | arXiv PDFs on agent memory + summaries: `memgpt`, `zep-graphiti`, `mem0`, `cognee-kg-llm`. |

## Areas

| Title | Path | Role |
|-------|------|------|
| Language specs | [language_specs/](language_specs/CONTEXT.md) | Formal DSL specifications — Starlark, HCL, CUE, CEL, Rego, Jsonnet; spec-writing patterns for BrainScript. |
| Tools | [tools/](tools/CONTEXT.md) | Popular third-party Rust dev tools (Miri, bacon, deny, …). |

## Repos

CLI / daemon projects (10):

| Title | Path | Role |
|-------|------|------|
| Atuin | [repos/atuin.md](repos/atuin.md) | Shell history — **closest analog** to brainstem (gRPC daemon + thin CLI). |
| Moltis | [repos/moltis.md](repos/moltis.md) | Personal agent server — large modular workspace, gateway architecture. |
| OpenFang | [repos/openfang.md](repos/openfang.md) | Agent OS — kernel/runtime/api split, single binary distribution. |
| Crabtalk | [repos/crabtalk.md](repos/crabtalk.md) | Agent daemon — explicit layering RFCs, protobuf over UDS. |
| Espanso | [repos/espanso.md](repos/espanso.md) | Background text expander — classic daemon + CLI + IPC crate split. |
| Vector | [repos/vector.md](repos/vector.md) | Observability daemon — long-running pipeline runtime, systemd packaging. |
| rust-analyzer | [repos/rust-analyzer.md](repos/rust-analyzer.md) | LSP server — long-lived process, massive workspace, xtask tooling. |
| ripgrep | [repos/ripgrep.md](repos/ripgrep.md) | CLI gold standard — library-first design without a daemon. |
| Starship | [repos/starship.md](repos/starship.md) | Shell prompt — single-crate CLI, config schema, fast startup. |
| Helix | [repos/helix.md](repos/helix.md) | Modal editor — helix-core library boundary, workspace conventions. |

Harness / test-runner projects (4):

| Title | Path | Role |
|-------|------|------|
| harness-rs | [repos/harness-rs.md](repos/harness-rs.md) | Coding-agent harness — modular crates, optional daemon, MCP. |
| agentic-harness | [repos/agentic-harness.md](repos/agentic-harness.md) | Agent runtime + CLI — small workspace, ship-to-CI story. |
| cargo-nextest | [repos/nextest.md](repos/nextest.md) | Test runner — subprocess isolation, config file conventions. |
| kitest | [repos/kitest.md](repos/kitest.md) | Composable test harness toolkit — `harness = false` building blocks. |

Parser / interpreter projects (13):

| Title | Path | Role |
|-------|------|------|
| cel-rust | [repos/cel-rust.md](repos/cel-rust.md) | Small compile→execute loop — **read first**. |
| Rune | [repos/rune.md](repos/rune.md) | Bytecode VM, diagnostics, mdBook. |
| Rhai | [repos/rhai.md](repos/rhai.md) | Embedded AST walker, host fn registration. |
| Starlark Rust | [repos/starlark-rust.md](repos/starlark-rust.md) | Syntax/eval split, analysis before run. |
| Nushell | [repos/nushell.md](repos/nushell.md) | `nu-parser` modular recursive descent. |
| Boa | [repos/boa.md](repos/boa.md) | Full lexer→AST→bytecode→VM pipeline. |
| winnow | [repos/winnow.md](repos/winnow.md) | Parser combinators — **likely BrainScript v1 pick**. |
| chumsky | [repos/chumsky.md](repos/chumsky.md) | Combinators with error recovery. |
| pest | [repos/pest.md](repos/pest.md) | PEG grammar generator. |
| Lalrpop | [repos/lalrpop.md](repos/lalrpop.md) | LR parser generator. |
| miette | [repos/miette.md](repos/miette.md) | Diagnostic reporting for `brain check`. |
| Ruff parser | [repos/ruff-parser.md](repos/ruff-parser.md) | Production hand-written lexer/parser patterns. |
| tree-sitter | [repos/tree-sitter.md](repos/tree-sitter.md) | Incremental parsing for future IDE support. |
