# Rust tooling research

Popular **third-party** Rust dev tools — outside the default `rustup` bundle (`rustc`, `cargo`, `rustfmt`, `clippy`, `rustdoc`). Written for **brain-cli** workflow and CI planning.

**Snapshot:** June 2026. Tools listed had releases or merges within roughly the last few months unless noted as slow-burn (e.g. loom).

## Folder structure

```text
research/tools/
├── CONTEXT.md
├── TOOL-PATTERNS.md
└── *.md              # one file per tool
```

## Contents

| Path | Description |
|------|-------------|
| [TOOL-PATTERNS.md](TOOL-PATTERNS.md) | How tools compose; recommended stack for brain-cli. |

## Tools by category

### Correctness & testing

| Tool | Path | Stars (approx) | Role |
|------|------|----------------|------|
| Miri | [miri.md](miri.md) | 6.4k | UB detection in `unsafe` via MIR interpreter |
| cargo-fuzz | [cargo-fuzz.md](cargo-fuzz.md) | 1.8k | libFuzzer harness scaffolding |
| cargo-mutants | [cargo-mutants.md](cargo-mutants.md) | 1.2k | Mutation testing — find weak tests |
| proptest | [proptest.md](proptest.md) | 2.2k | Property-based testing |
| insta | [insta.md](insta.md) | 2.9k | Snapshot testing |
| loom | [loom.md](loom.md) | 2.7k | Concurrency model checker |
| cargo-llvm-cov | [cargo-llvm-cov.md](cargo-llvm-cov.md) | 1.4k | LLVM source coverage |
| cargo-hack | [cargo-hack.md](cargo-hack.md) | 840 | Feature-matrix testing |

**Also see:** [nextest](../repos/nextest.md) (test runner — lives under `research/repos/`).

### Supply chain & API stability

| Tool | Path | Stars | Role |
|------|------|-------|------|
| cargo-deny | [cargo-deny.md](cargo-deny.md) | 2.3k | Licenses, bans, advisories, duplicates |
| cargo-audit | [cargo-audit.md](cargo-audit.md) | via RustSec | CVE advisory scan (lighter than deny) |
| cargo-semver-checks | [cargo-semver-checks.md](cargo-semver-checks.md) | 1.6k | Breaking-change detection for libraries |

### Build speed & CI

| Tool | Path | Stars | Role |
|------|------|-------|------|
| sccache | [sccache.md](sccache.md) | 7.4k | Shared compiler artifact cache |
| mold | [mold.md](mold.md) | 16.6k | Fast linker |
| cargo-chef | [cargo-chef.md](cargo-chef.md) | 2.6k | Docker layer caching for deps |
| cross | [cross.md](cross.md) | 8.2k | Cross-compile/test in containers |

### Dev loop & ergonomics

| Tool | Path | Stars | Role |
|------|------|-------|------|
| bacon | [bacon.md](bacon.md) | 3.3k | Background `cargo check` / test TUI |
| watchexec | [watchexec.md](watchexec.md) | 7.0k | Language-agnostic file watcher |
| just | [just.md](just.md) | 34k | Command runner (`justfile`) |
| cargo-binstall | [cargo-binstall.md](cargo-binstall.md) | 2.7k | Install release binaries without compiling |
| cargo-expand | [cargo-expand.md](cargo-expand.md) | 3.1k | Expand macros for debugging |

### Runtime debugging & quality

| Tool | Path | Stars | Role |
|------|------|-------|------|
| tokio-console | [tokio-console.md](tokio-console.md) | 4.5k | Live async task introspection |
| typos | [typos.md](typos.md) | 4.0k | Spell checker for source/docs |
| taplo | [taplo.md](taplo.md) | 2.3k | TOML format, lint, LSP |

## Explicitly out of scope here

Built into rustup or so universal they're not “discoverable extras”:

- `rustfmt`, `clippy`, `rust-analyzer` (see [rust-analyzer repo note](../repos/rust-analyzer.md))
- `cargo test`, `cargo tree`, `cargo add` (built into modern cargo)

**Index of everything:** [tools.corrode.dev](https://tools.corrode.dev/) (community catalog; corrode archived the index but content remains useful).
