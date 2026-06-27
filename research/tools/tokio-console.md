# tokio-console (`tokio-rs/console`)

**What it is:** **Live debugger for async Rust** — tasks, polls, wakers, resource usage over gRPC from running app.

| | |
|---|---|
| **URL** | https://github.com/tokio-rs/console |
| **Stars** | ~4.5k |
| **Last push** | 2026-06-22 |
| **Install** | `cargo install tokio-console`; add `console-subscriber` to app |

---

## Setup

In `braind`:

```toml
console-subscriber = "0.4"
```

```rust
console_subscriber::init();
```

Run app with `RUSTFLAGS="--cfg tokio_unstable"` (see upstream docs), then:

```bash
tokio-console
```

---

## What you see

- Stuck tasks (poll forever)
- Long-running awaits (Ollama HTTP)
- Spawn hierarchy

---

## brainstem relevance

**High value when `braind` async bugs appear:**

- Session hangs after Ollama timeout
- gRPC stream backpressure
- Daemon doesn't shut down cleanly

Not needed at bootstrap — add when async complexity hurts.

**Pairs with** `tracing` (you'll already have spans; console is task-level).
