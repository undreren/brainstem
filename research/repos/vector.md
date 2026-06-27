# Vector (`vectordotdev/vector`)

**Why you care:** Production-grade **long-running Rust daemon** — topology model, systemd packaging, signal handling, reload semantics. Not an agent stack, but the ops playbook is excellent.

| | |
|---|---|
| **URL** | https://github.com/vectordotdev/vector |
| **Stars** | ~22k |
| **Last push** | 2026-06-24 |
| **License** | MPL-2.0 |
| **Version** | 0.57.0 |

---

## What it does

Observability pipeline: ingest logs/metrics (sources) → transform → ship to sinks (Elasticsearch, Kafka, etc.). Runs as **agent** (per-host) or **aggregator** (central).

---

## Process model

Single `vector` binary:

- **Daemon mode** (default): loads `vector.yaml`, runs pipeline until signal.
- **CLI subcommands**: `validate`, `test`, `graph`, `tap`, API queries.
- **Management API** optional for health/reload.

```
vector.yaml ──► topology builder ──► concurrent task per component
                                         │
                                    sources → transforms → sinks
```

Documented models: [pipeline](https://vector.dev/docs/architecture/pipeline-model/), [runtime](https://vector.dev/docs/architecture/runtime-model/), [concurrency](https://vector.dev/docs/architecture/concurrency-model/).

---

## Structure

Monolithic package with large workspace:

```
vector/                 # Main binary + lib
lib/                    # Shared libraries
  vector-core/
  vector-config/
  vector-common/
  codecs, vrl, ...
src/                    # Sources, transforms, sinks (hundreds of modules)
tests/integration/
config/examples/
distribution/systemd/   # vector.service unit
```

Not a small workspace — **feature-gated components** and internal libs avoid compiling everything into one module tree.

---

## Key dependencies (representative)

| Area | Crates |
|------|--------|
| Async | tokio |
| HTTP | hyper, axum (API) |
| Config | TOML/YAML, schemars |
| Scripting | VRL (custom DSL) |
| Observability | metrics, tracing |
| Release | `lto = fat`, single codegen unit |

---

## Ops patterns worth stealing

1. **`vector validate`** — config check before start → `brain doctor` / `brain validate`.
2. **systemd unit in repo** — `distribution/systemd/vector.service` with `EnvironmentFile`.
3. **Graceful shutdown** — drain in-flight work on SIGTERM.
4. **Reload topology** without full process restart (SIGHUP) — consider for BrainScript skill hot-reload later.
5. **Integration test crate** separate from unit tests.

---

## Lessons for brain-cli

Vector is the reference for **"how to run Rust as a system service"** — not for agent architecture.

| Vector pattern | brain-cli use |
|----------------|---------------|
| validate subcommand | validate `.bs` + config before `braind` start |
| systemd/launchd units | ship templates in `design/` or `src/packaging/` |
| signal handling | clean shutdown of Ollama streams, sessions |
| topology/config model | later: pipeline of tools/providers |

---

## brain-cli mapping

Loose — `braind` is closer to Atuin than Vector. Still read Vector for **daemon ops** when you write launchd plist and graceful shutdown.
