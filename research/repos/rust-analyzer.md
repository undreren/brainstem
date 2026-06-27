# rust-analyzer (`rust-lang/rust-analyzer`)

**Why you care:** Exemplar **long-lived language server** — massive workspace, strict crate graph, `xtask` automation, LSP as IPC. Same "daemon outlives clients" model as `braind`.

| | |
|---|---|
| **URL** | https://github.com/rust-lang/rust-analyzer |
| **Stars** | ~16.6k |
| **Last push** | 2026-06-24 |
| **License** | MIT OR Apache-2.0 |
| **Edition** | Rust 2024, MSRV 1.95 |

---

## What it does

Rust IDE backend: incremental parsing, type inference, completions, refactors. Runs as `rust-analyzer` LSP server; editors are thin clients.

---

## Process model

```
Editor (VS Code, Helix, …) ──LSP (stdio/socket)──► rust-analyzer
                                                      │
                                              salsa incremental DB
                                                      │
                                              cargo project model
```

- **Single long-lived process** holds all analysis state.
- Multiple editor windows = multiple LSP clients to one server (or one per workspace depending on config).
- **Proc-macro server** optional separate process for macro expansion isolation.

---

## Workspace layout (~40 crates)

Grouped by layer:

| Layer | Crates |
|-------|--------|
| Syntax | `parser`, `syntax`, `syntax-bridge`, `mbe`, `tt` |
| HIR | `hir-def`, `hir-ty`, `hir-expand`, `hir` |
| IDE API | `ide`, `ide-db`, `ide-completion`, `ide-assists`, `ide-diagnostics` |
| Project | `project-model`, `load-cargo`, `vfs`, `vfs-notify` |
| Infra | `base-db`, `salsa`, `profile`, `stdx`, `paths` |
| Binary | `rust-analyzer` (thin main) |
| Tooling | `xtask/` |

**Pattern:** Deep crate graph with **acyclic dependencies** — `hir` doesn't depend on `ide`.

---

## Key dependencies

| Area | Crates |
|------|--------|
| Incremental | salsa |
| LSP | lsp-server, lsp-types |
| Async | tokio (selective) |
| Errors | anyhow in binary |

---

## Engineering practices

1. **`xtask`** — `cargo xtask dist`, codegen, release. Keeps `build.rs` hacks out of library crates.
2. **Dev profile package opts** — speed up local test compiles by optimizing hot deps (`rowan`, `salsa`).
3. **test-fixture / test-utils** — shared test harness crates in workspace.
4. **Thin binary** — `rust-analyzer` crate is wiring; logic in `ide` + `hir`.

---

## Lessons for brainstem

### Take

- **Client/server state ownership** — server owns sessions; clients are disposable (like `brain` CLI exiting while `braind` holds vars/frames).
- **Thin binary, fat libs** — same as handover plan.
- **xtask** when you need proto gen, dist, installer scripts.
- **Separate integration test utilities crate** for gRPC client helpers.

### Different

- LSP not gRPC — but both are "schema-defined RPC over a stream."
- Incremental salsa DB — overkill for brainstem v1 unless BrainScript gets incremental compile.

---

## brainstem mapping

| rust-analyzer | brainstem |
|---------------|-----------|
| LSP server | `braind` gRPC |
| `ide` API | `brain-core` public API |
| Editor client | `brain` CLI |
| `project-model` | ICM index loader (optional) |
| `xtask` | proto gen + packaging |
