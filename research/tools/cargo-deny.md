# cargo-deny (`EmbarkStudios/cargo-deny`)

**What it is:** Cargo subcommand to **lint your dependency graph** — licenses, banned crates, duplicate versions, security advisories.

| | |
|---|---|
| **URL** | https://github.com/EmbarkStudios/cargo-deny |
| **Book** | https://embarkstudios.github.io/cargo-deny/ |
| **Stars** | ~2.3k |
| **Last release** | 0.19.9 (2026-06-15) |
| **Install** | `cargo binstall cargo-deny` or `cargo install cargo-deny` |

---

## Quick start

```bash
cargo deny init      # creates deny.toml
cargo deny check     # all checks
cargo deny check advisories licenses bans
```

---

## Check types

| Check | Purpose |
|-------|---------|
| **advisories** | RustSec CVE database |
| **licenses** | SPDX allow/deny list |
| **bans** | Deny specific crates or multiple versions |
| **sources** | Where deps may come from (crates.io only, etc.) |

---

## vs cargo-audit

| cargo-audit | cargo-deny |
|-------------|------------|
| Advisories only | Advisories + licenses + bans + duplicates |
| Minimal config | `deny.toml` policy file |
| Fast to add | Team policy as code |

**Recommendation:** use **deny** as the one CI gate; audit is fine if you want minimal setup before deny.

---

## brainstem relevance

- Run once `brain-core` pulls in `tonic`, `tokio`, `sqlx`, etc.
- Set allow-list for licenses matching your MIT/Apache intent.
- Ban duplicate versions of `syn`, `windows`, etc. early in workspace growth.

**Standalone mode:** build with `standalone` feature for Docker images without full cargo.
