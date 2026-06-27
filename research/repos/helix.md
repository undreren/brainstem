# Helix (`helix-editor/helix`)

**Why you care:** Large **application workspace** with a hard boundary around `helix-core` — how to keep a complex Rust app modular without 50 microcrates.

| | |
|---|---|
| **URL** | https://github.com/helix-editor/helix |
| **Stars** | ~45k |
| **Last push** | 2026-06-24 |
| **License** | MPL-2.0 |

---

## What it does

Modal text editor (Kakoune-inspired). Terminal UI, built-in LSP client, tree-sitter syntax.

---

## Structure

Workspace with **editor crates** + **`helix-core`** library:

```
helix-term/       # Application (TUI, keybindings)
helix-tui/        # Terminal UI framework
helix-view/       # View state
helix-core/       # Buffer, rope, selection, commands (editor-agnostic)
helix-lsp/        # LSP client
helix-dap/        # Debug adapter
helix-loader/     # Config/themes
runtime/          # Tree-sitter queries, themes
```

**Pattern:** `helix-core` has no TUI dependency — could embed in other tools.

---

## Key dependencies

| Area | Crates |
|------|--------|
| Text | ropey, tree-sitter |
| Async | tokio (LSP, DAP) |
| LSP | lsp-types |
| Config | toml |

---

## Process model

Single process (no separate daemon). **LSP clients** spawn `rust-analyzer` etc. as child processes — similar to how `brain` could spawn `braind` if not running.

---

## Lessons for brain-cli

1. **`helix-core` boundary** — map to `brain-core` (no CLI, no tonic).
2. **Separate wire protocol crate** — `helix-lsp` ↔ `brain-proto`.
3. **Runtime assets directory** — queries/themes; brain-cli has `brainscript/` examples.
4. **Book + docs/** for contributor onboarding.

Not a daemon reference — an **application layering** reference.

---

## brain-cli mapping

| Helix | brain-cli |
|-------|-----------|
| `helix-core` | `brain-core` |
| `helix-term` | `brain` CLI + future TUI |
| `helix-lsp` | gRPC client to `braind` |
| spawns LSP servers | `brain` ensures `braind` running |
