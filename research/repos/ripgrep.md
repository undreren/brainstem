# ripgrep (`BurntSushi/ripgrep`)

**Why you care:** Gold standard for **CLI ergonomics** and **library-first design** — even though there's no daemon. How to keep a binary thin and fast.

| | |
|---|---|
| **URL** | https://github.com/BurntSushi/ripgrep |
| **Stars** | ~65k |
| **Last push** | 2026-06-21 |
| **License** | Unlicense OR MIT |
| **Version** | 15.1.0 |

---

## What it does

Fast recursive grep respecting `.gitignore`. The `rg` binary is a thin wrapper over reusable crates.

---

## Structure

**Not a typical workspace root binary** — root `Cargo.toml` is both package and workspace:

```
ripgrep/ (root package → rg binary)
crates/
  grep/           # Meta crate re-exporting search stack
  ignore/         # gitignore-aware walking
  regex/          # Regex wrapper
  searcher/       # Core search engine
  printer/        # Output formatting
  cli/            # CLI argument helpers (shared patterns)
  globset/        # Glob matching
  matcher/        # Matcher trait abstraction
  pcre2/          # Optional PCRE2 backend
```

Binary entry: `crates/core/main.rs` (named `rg`).

---

## Key dependencies

| Area | Crates |
|------|--------|
| CLI parsing | **lexopt** (not clap) — minimal, fast |
| Errors | anyhow |
| Output | termcolor, textwrap |
| Search | bstr, regex crate |
| Allocator | jemalloc on musl x86_64 |

**No async, no tokio** — pure sync I/O. Right tool for CPU/IO bound CLI.

---

## Design patterns

1. **Trait-based matcher** — `matcher` crate abstracts regex vs pcre2.
2. **Crates published independently** — `grep`, `ignore` used by other projects.
3. **Feature flags** — `pcre2` optional.
4. **Release profile `release-lto`** — fat LTO for dist builds.
5. **Man page + completions generated in build.rs** — polish matters.

---

## Lessons for brain-cli

ripgrep won't teach you daemons, but it teaches **CLI craft**:

| Pattern | Apply to `brain` CLI |
|---------|----------------------|
| Thin main | Parse → call lib → exit |
| Consistent error UX | anyhow context chains |
| Fast startup | defer heavy init to `braind` |
| Subcrates for testability | formatters/streaming in lib, not main |
| Integration test binary | `tests/tests.rs` pattern |

**Note:** brain-cli should use **clap** (ecosystem standard for multi-subcommand tools); ripgrep uses lexopt because `rg` has unusual argv needs.

---

## brain-cli mapping

| ripgrep | brain-cli |
|---------|-----------|
| `searcher` + `printer` | `brain-core` runtime + CLI formatters |
| `rg` binary | `brain` binary |
| Published `ignore` crate | future: publish `brain-proto` if needed |

Use ripgrep when designing **output streaming**, **exit codes**, and **flag naming** — not IPC.
