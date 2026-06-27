# cargo-nextest (`nextest-rs/nextest`)

**Why you care:** Industry-standard **Rust test runner** — subprocess isolation, parallel integration tests, config file conventions. Atuin uses it; brainstem should too for `braind` integration tests.

| | |
|---|---|
| **URL** | https://github.com/nextest-rs/nextest |
| **Stars** | ~3k |
| **Last push** | 2026-06-24 |
| **License** | MIT OR Apache-2.0 |

---

## What it is

Not an agent harness — a **test harness runner** replacing `cargo test` for large projects.

```
cargo nextest run
```

Each test runs in its own process → better isolation, parallel safe, captures output cleanly.

---

## Workspace

```
cargo-nextest/        # CLI users install
nextest-runner/       # Core runner
nextest-metadata/     # Test listing
nextest-filtering/    # Filter expressions
integration-tests/
workspace-hack/       # unify dependency features
```

---

## Key features

| Feature | Benefit |
|---------|---------|
| Per-test process | No shared global state bugs |
| `.config/nextest.toml` | Retry, slow test timeouts, profile per CI/local |
| Filter sets | `cargo nextest run -E 'test(integration)'` |
| libtest-compatible output | Drop-in for most workflows |

---

## Config pattern (from Moltis/Atuin)

```toml
# .config/nextest.toml
[profile.ci]
retries = 2
slow-timeout = "60s"
```

---

## Lessons for brainstem

1. **Use nextest for integration tests** that talk to `braind` over gRPC — avoid test pollution in shared daemon state.
2. **Separate profiles** — `ci` vs `local` (local may start `braind` fixture).
3. **Not a replacement** for custom harnesses (kitest) — complementary.

---

## brainstem mapping

| nextest | brainstem |
|---------|-----------|
| Test runner | CI for `src/` workspace |
| Integration profile | spawn `braind` fixture per test suite |
| Not applicable | agent loop itself |

**Action:** add `.config/nextest.toml` when first integration test lands.
