# cross (`cross-rs/cross`)

**What it is:** **“Zero setup” cross-compilation** — builds Rust projects in Docker containers with correct toolchains for target triples.

| | |
|---|---|
| **URL** | https://github.com/cross-rs/cross |
| **Stars** | ~8.2k |
| **Last push** | 2026-06-06 |
| **Install** | `cargo binstall cross` |

---

## Usage

```bash
cross build --target aarch64-unknown-linux-gnu
cross test --target x86_64-unknown-linux-gnu
```

Uses `Cross.toml` for custom images, env, pre-build hooks.

---

## vs plain cargo

| cross | cargo build --target |
|-------|----------------------|
| Dockerized sysroot | You install linkers/libs |
| Consistent CI | Host-dependent |

---

## brainstem relevance

HANDOVER says **macOS first, Windows not v1**. cross matters when:

- Linux CI binaries
- ARM server deploy
- Testing `braind` on Linux from Mac

**Defer** until non-macOS targets are real.
