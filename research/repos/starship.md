# Starship (`starship/starship`)

**Why you care:** Polished **single-crate CLI** with rich config — schema export, cross-shell support, fast cold start. Good reference for `brain` UX polish without workspace sprawl.

| | |
|---|---|
| **URL** | https://github.com/starship/starship |
| **Stars** | ~58k |
| **Last push** | 2026-06-22 |
| **License** | ISC |
| **Version** | 1.25.1 |

---

## What it does

Minimal shell prompt: reads config, collects git/battery/etc. modules, prints one line. Invoked every shell draw — **latency obsessed**.

No daemon; each invocation is a fresh process (opposite of brain-cli, but relevant for fast CLI paths).

---

## Structure

**Single crate** (not a workspace):

```
src/
  main.rs
  config.rs
  modules/     # git, rust, node, …
  formatter.rs
  print.rs
build.rs       # shadow-rs for version metadata
```

Optional feature crates via dependencies (`starship-battery`).

---

## Key dependencies

| Area | Crates |
|------|--------|
| CLI | clap 4 (derive, cargo, unicode) |
| Config | toml, toml_edit, jsonc-parser |
| Schema | schemars (optional `config-schema` feature) |
| Git | gix (carefully feature-pruned) |
| Parallelism | rayon (module collection) |
| Time | jiff |
| Build | shadow-rs |

---

## Patterns

1. **Config schema in repo** — `.github/config-schema.json` for editor validation. Do same for `brain.toml`.
2. **Feature flags for heavy deps** — `battery`, `notify` optional.
3. **clap_complete + nushell completions** — ship completions for `brain`.
4. **Process-per-invocation** proves shell tools must be **milliseconds** — reinforces why `braind` must own heavy state.

---

## Lessons for brain-cli

| Starship | brain-cli |
|----------|-----------|
| Every prompt = new process | Every `brain prompt` should RPC to warm `braind` |
| Config schema | BrainScript + daemon config schema |
| Module plugin pattern | tool/skill registration (later) |
| `starship explain` | `brain explain` for plan/debug |

Single-crate works for Starship's scope. brain-cli **needs** a workspace — but keep `brain` binary crate as small as Starship's main.

---

## brain-cli mapping

Borrow **UX and config** patterns, not architecture. Starship is the anti-daemon — it shows what happens when you *can't* keep state (optimize differently).
