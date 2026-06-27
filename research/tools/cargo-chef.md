# cargo-chef (`LukeMathWalker/cargo-chef`)

**What it is:** Splits Docker builds into **dependency layer** (cached) + **app layer** (rebuilds on code change).

| | |
|---|---|
| **URL** | https://github.com/LukeMathWalker/cargo-chef |
| **Stars** | ~2.6k |
| **Last push** | 2026-04-13 |
| **Install** | `cargo install cargo-chef` |

---

## Pattern

```dockerfile
FROM rust AS chef
RUN cargo install cargo-chef
WORKDIR /app
COPY . .
RUN cargo chef prepare --recipe-path recipe.json

FROM rust AS builder
COPY --from=chef /app/recipe.json .
RUN cargo chef cook --release --recipe-path recipe.json
COPY . .
RUN cargo build --release
```

`recipe.json` fingerprints manifests; **cook** compiles deps only when lockfile changes.

---

## When to use

- Dockerized `braind` deployments
- CI building container images every commit

**Not useful** for plain `cargo build` on Mac Studio without Docker.

---

## brain-cli relevance

Defer until you ship a `braind` Docker image. Pair with [sccache](sccache.md) for non-Docker CI.
