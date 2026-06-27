# cargo-mutants (`sourcefrog/cargo-mutants`)

**What it is:** **Mutation testing** — automatically edits your source (`>` → `>=`, delete return value) and runs tests; **surviving mutants** = weak tests.

| | |
|---|---|
| **URL** | https://github.com/sourcefrog/cargo-mutants |
| **Stars** | ~1.2k |
| **Last push** | 2026-06-06 |
| **Install** | `cargo binstall cargo-mutants` |

---

## Usage

```bash
cargo mutants
cargo mutants -p brain-script --no-shuffle
```

CPU-heavy: each mutant is a full test run. Scope to changed crates in CI.

---

## vs coverage

| Coverage | Mutants |
|----------|---------|
| Line executed | Assertion would fail if logic wrong |
| 100% lines possible with useless tests | Finds untested branches |

---

## brain-cli relevance

Run periodically on `brain-script` privilege checker — mutants that flip `allow`/`deny` should kill tests.

Pair with [nextest](../repos/nextest.md) as runner (`cargo mutants --runner cargo nextest`).

**Not daily dev** — weekly CI or pre-release.
