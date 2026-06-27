# cargo-audit (`RustSec` / `rustsec/cargo-audit`)

**What it is:** Scans `Cargo.lock` against the **[RustSec advisory database](https://rustsec.org/)** for known CVEs in dependencies.

| | |
|---|---|
| **URL** | https://github.com/RustSec/rustsec (tool: `cargo-audit`) |
| **Stars** | RustSec org ~1.9k |
| **Last push** | 2026-06-24 |
| **Install** | `cargo install cargo-audit` |

---

## Usage

```bash
cargo audit
cargo audit --deny warnings   # fail CI on unmaintained too
```

---

## When to use

- **Minimal security CI** — one command, no config file.
- **Complement** to Dependabot/Renovate — catches known bad versions already locked.

---

## vs cargo-deny

Most teams eventually migrate to **[cargo-deny](cargo-deny.md)** for licenses + bans + advisories in one `deny.toml`.

Keep audit if you want the lightest possible gate; switch to deny when policy grows.

---

## brainstem relevance

Low urgency while workspace is std + a few deps; add to CI before first external contributor or binary release.
