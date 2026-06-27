# typos (`crate-ci/typos`)

**What it is:** **Spell checker for source code** — fast, low false-positive, runs in CI.

| | |
|---|---|
| **URL** | https://github.com/crate-ci/typos |
| **Stars** | ~4.0k |
| **Last push** | 2026-06-04 |
| **Install** | `cargo binstall typos-cli` |

---

## Usage

```bash
typos
typos research/ brainscript/ design/
```

Config: `_typos.toml` for allowed words (`braind`, `Ollama`, `BrainScript`).

---

## brain-cli relevance

ICM repo has lots of prose (`CONTEXT.md`, HANDOVER, research). Typos catches embarrassment before readers do.

One line in CI:

```yaml
- run: typos
```

**crate-ci** also maintains `cargo-release` — same org, solid tooling.
