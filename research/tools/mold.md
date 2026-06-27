# mold (`rui314/mold`)

**What it is:** A **fast linker** — drops final link time dramatically on large Rust binaries (often 5–10× vs default ld).

| | |
|---|---|
| **URL** | https://github.com/rui314/mold |
| **Stars** | ~16.6k |
| **Last push** | 2026-06-16 |
| **License** | AGPL-3.0 (linker); check compliance for distributed binaries |

---

## Usage (Linux)

```bash
# .cargo/config.toml
[target.x86_64-unknown-linux-gnu]
linker = "clang"
rustflags = ["-C", "link-arg=-fuse-ld=/usr/bin/mold"]
```

macOS: **sold** (mold port) or stick to default lld — mold's headline wins are Linux CI.

---

## When it matters

- Large binaries (`braind` + debug symbols + many deps)
- **Dev cycle:** link is often 30–50% of `cargo build` on big projects
- CI release builds

---

## brainstem relevance

Low priority at bootstrap (small workspace). Add when `braind` link exceeds ~10s on Linux CI.

**Not a Rust crate** — system tool. Very popular in Rust circles despite being C++.
