# cargo-semver-checks (`obi1kenobi/cargo-semver-checks`)

**What it is:** **Semver linter for Rust libraries** — detects API-breaking changes between versions using rustc-driven analysis.

| | |
|---|---|
| **URL** | https://github.com/obi1kenobi/cargo-semver-checks |
| **Stars** | ~1.6k |
| **Last push** | 2026-06-22 |
| **Install** | `cargo install cargo-semver-checks` |

---

## Usage

```bash
cargo semver-checks check-release
cargo semver-checks check-release --baseline-version 0.1.0
```

Catches: removed public items, changed signatures, enum variant changes, etc.

---

## When to use

- Publishing **`brain-proto`**, `brain-script` as libraries
- CI on release PRs

**Skip** for application-only binaries (`brain`, `braind`) that aren't crates.io deps.

---

## brain-cli relevance

Relevant when/if you publish crates for third-party BrainScript tooling. Internal workspace-only v1: low priority.

**Popular in library ecosystem** — less known to app devs, hence inclusion here.
