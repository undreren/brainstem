# Testing methodology

Concrete, implementable test strategy for brain-cli. Synthesizes [design/HANDOVER.md](../design/HANDOVER.md) §10, [research/tools/TOOL-PATTERNS.md](../research/tools/TOOL-PATTERNS.md), and ICM harness conventions (`icm-agent/dev/testing.md`, June 2026 conversations on use-case trees, golden fixtures, and WireMock LLMs).

**Goal:** CI is fast and deterministic; LLM quality is validated on-demand with **temperature 0** goldens; agent flows are tested as **continuation trees** without shared mutable fixtures.

---

## 1. Test pyramid (overview)

```text
                    ┌─────────────────────┐
                    │ L6  Live Ollama     │  BRAIN_LIVE_OLLAMA=1, nightly/manual
                    │     (few)           │
                    ├─────────────────────┤
                    │ L5  E2E scripts     │  brain run WeekendAgent.bs + mock LLM
                    ├─────────────────────┤
                    │ L4  gRPC integration│  braind + tonic client + WireMock
                    ├─────────────────────┤
                    │ L3b Golden master   │  temp=0 real model, disk diff, on-demand
                    ├─────────────────────┤
                    │ L3a Use-case tree   │  one CLI cmd, WireMock LLM, always-on
                    ├─────────────────────┤
                    │ L2  Structural      │  brain check corpus, buf lint proto
                    ├─────────────────────┤
                    │ L1  Unit / contract │  parser, VM, privileges, proto snapshots
                    └─────────────────────┘
```

| Layer | Runner | LLM | CI default |
|-------|--------|-----|------------|
| L1 | `cargo nextest run` | none | yes |
| L2 | `cargo nextest` + `buf lint` | none | yes |
| L3a | `cargo nextest` (use_cases) | WireMock | yes |
| L3b | `cargo nextest -P golden` | Ollama **temp=0** | no (on-demand) |
| L4 | `cargo nextest` (integration) | WireMock | yes |
| L5 | `cargo nextest` (e2e) | fixture sequences | yes |
| L6 | `cargo nextest -P live` | real Ollama | no |

**Never block CI on a live LLM.**

---

## 2. Layer 1 — Unit & contract tests

### 2.1 Scope

| Area | Location | Assertions |
|------|----------|------------|
| Lexer/parser | `brain-script` unit tests | AST shape, spans |
| Privilege checker | `brain-script` | `E010`–`E030` codes |
| Typecheck | `brain-script` | `E020` |
| VM primitives | `brain-core` | frames, vars, spill, `when` |
| Escalation stack | `brain-core` | push/pop/inject |
| ICM index parse | `brain-icm` | routing JSON |
| Proto round-trip | `tests/contract/` | serde equality |
| RunEvent ordering | `brain-core::event` | reducer invariants |

### 2.2 Tools

- **insta** — snapshot BrainIR JSON, miette diagnostics, emitted plans
- **rstest** — parametrized `.bs` parse cases
- **proptest** — parse invariants (optional: round-trip parse → print → parse)

### 2.3 Fixture paths

```text
src/tests/fixtures/
├── brainscript/           # valid .bs (must parse)
├── brainir/               # expected IR JSON per input
├── compile_errors/        # .bs + expected diagnostic code file
│   ├── unknown_tool.bs
│   └── unknown_tool.expected.json
└── grpc/                  # RunEvent .jsonl golden streams
```

### 2.4 Stable compile error codes

| Code | Meaning | Test |
|------|---------|------|
| `E001` | Parse error | `compile_errors/*.bs` |
| `E010` | Unknown tool | privilege corpus |
| `E011` | Unknown agent | privilege corpus |
| `E012` | Unknown skill | privilege corpus |
| `E020` | Type mismatch | typecheck corpus |
| `E030` | Privilege violation | privilege corpus |
| `E040` | Frame policy violation | runtime corpus |

### 2.5 Deterministic layers (must not use LLM)

Parser, typecheck, privileges, `when` evaluation, tool schema validation, var spill, escalation stack, ICM index parse, BrainIR lowering.

---

## 3. Layer 2 — Structural gates

Always-on checks separate from scenario tests.

| Gate | Command | Fails when |
|------|---------|------------|
| Format | `cargo fmt --check` | style drift |
| Lint | `cargo clippy -D warnings` | warnings |
| Proto | `buf lint src/proto` | proto style/breaking |
| Example agents | `brain check brainscript/examples/*.md` | examples don't compile |
| Repo self-check | `brain check` on fixture ICM mini-repos | index drift |

Layer 2 is **not** a use-case-tree node — it validates static corpus, not command sequences.

---

## 4. Layer 3a — Use-case tree (continuation tests)

Adapted from ICM harness testing. These are the **continuation tests**: each scenario continues from a prior scenario's **end state**.

### 4.1 Rules

1. **Tree, not list** — use cases form a directed tree (branching allowed).
2. **One command per test** — each test invokes exactly **one** new `brain` subcommand under assertion.
3. **Ancestor replay for setup** — before the command under test, replay all ancestor use cases **from root to parent**, **without assertions**. Setup only.
4. **Initial state** — root nodes start from empty temp workdir or copied seed tree; child nodes inherit disk + session state left by parent chain.
5. **Fake LLM only** — WireMock (or `FixtureProvider`) serves recorded `/api/chat` sequences from `fixtures/ollama/`. **No real model.**
6. **Inline assertions** — exit code, stderr diagnostics, selected stdout lines, targeted file reads. **No separate golden stdout files.**
7. **Normal Rust tests** — `#[test]` / `tokio::test` in `tests/use_cases/`; fast enough for every `cargo nextest run`.

### 4.2 Naming & registry

```text
tests/use_cases/
├── mod.rs                 # UseCaseDef registry, ancestor chains
├── uc_001_init_session.rs
├── uc_002_check_weekend_agent.rs   # continues uc_001
├── uc_003_run_deterministic.rs     # continues uc_002
└── uc_010_emit_plan.rs             # branches from uc_001
```

Each file exports:

```rust
pub fn def() -> UseCaseDef {
    UseCaseDef {
        id: "uc_003",
        ancestors: &["uc_001", "uc_002"],
        command: brain_cmd(&["run", "WeekendAgent.bs", "--dry-run"]),
        wiremock: "weekend_deterministic",
        assert: |ctx| { /* inline */ },
    }
}
```

### 4.3 UseCaseRunner algorithm

```text
fn run(uc_id):
  1. workdir = tempfile::tempdir()
  2. for ancestor in ancestors(uc_id):
       run_brain_command(ancestor.command)   // NO assert
       // mutates workdir + session via braind
  3. mount_wiremock(fixtures/ollama/{wiremock}/)
  4. spawn_braind(socket=random, ollama=mock_url)
  5. result = run_brain_command(uc.command)  // THE test
  6. assert exit code, stderr, events, disk paths
  7. teardown braind + mock
```

### 4.4 What to test in 3a

| Use case | Command | Mock fixture |
|----------|---------|--------------|
| Fresh check | `brain check agent.bs` | none |
| Compile to IR | `brain compile -o out.json` | none |
| Dry-run skill | `brain run agent.bs --dry-run` | none |
| Prompt emit-plan | `brain prompt "…" --emit-plan --no-execute` | `emit_plan_sequence.json` |
| Run with choose | `brain run ChessNews.bs` | `chess_choose_sequence.json` |
| Session resume | `brain prompt … --session {id}` | prior session fixture |
| Mode lattice | `brain chat` + mode flags | `ask_mode_sequence.json` |

### 4.5 Distinction: use-case vs golden fixture

| | Use-case (3a) | Golden (3b) |
|---|---------------|-------------|
| State buildup | ancestor replay | copy `project/` tree |
| LLM | WireMock | real Ollama temp=0 |
| Assertions | inline Rust | full disk diff |
| CI | always-on | on-demand |

Use-case tests **never import golden `project/` trees** for setup — they build state by executing prior commands.

---

## 5. Layer 3b — Golden master (temperature 0)

For scenarios where **real model behavior** must be validated (plan synthesis quality, multi-turn tool calling). Adapted from ICM golden fixtures + synthie "golden master" pressure-testing discussion.

### 5.1 Rules

1. **Temperature 0** — Ollama request `options.temperature = 0` (and pinned model tag in fixture metadata).
2. **Pinned model + prompt version** — fixture `meta.toml` records `model`, `compiler_prompt_hash`; lockfile semantics (like ICM `icm compile`).
3. **Fixture layout** (from ICM convention):

```text
tests/fixtures/golden/<name>/
├── meta.toml              # model, temp, seed, prompt version
├── project/               # input workdir tree (ICM repo or brainscript/)
├── golden/                # expected output tree after run
└── ollama/                # optional: seed recordings for first capture
```

4. **Run flow:**

```text
copy project/ → actual/ (temp)
run scenario command against actual/
diff actual/ vs golden/ (full tree)
diff stderr/stdout per meta.toml rules
```

5. **Cadence:** `cargo nextest run -P golden` — **on-demand** during dev; mandatory in future full QA orchestration script; **not** default CI.

6. **Updating goldens:** intentional `BRAIN_UPDATE_GOLDEN=1` flag; never auto-update in CI.

### 5.2 When to use 3b vs 3a

| Use 3a (WireMock) | Use 3b (golden master) |
|-------------------|------------------------|
| Harness routing, tools, events | Model output shape drift |
| Regression on deterministic code | `--emit-plan` text stability |
| Fast PR CI | Pre-release QA |
| Exact tool_call sequences | "Did synthesis quality regress?" |

### 5.3 Slow test policy

Golden master suites are **slow** (real inference). Mitigations:

- Separate nextest profile with `slow-timeout = "300s"`
- Run on Mac Studio locally before release
- Shard by agent file
- Keep corpus small (<10 scenarios v1)

---

## 6. Layer 4 — gRPC integration tests

| Test | Setup | Validates |
|------|-------|-----------|
| `daemon_health` | `BraindFixture::spawn()` | `DaemonService/Health` |
| `compile_service` | mock none | gRPC compile path |
| `run_event_stream` | WireMock Ollama | ordered `RunEvent` vs `fixtures/grpc/*.jsonl` |
| `session_persistence` | SQLite temp | session survives CLI disconnect |

**Tooling:** `brain-testkit::BraindFixture`, tonic client, `serial_test` only if sharing one daemon (prefer per-test spawn).

**Runner:** nextest `integration` filter, retries=2 in CI profile.

---

## 7. Layer 5 — E2E agent scripts

Few end-to-end tests exercising full stack:

```text
tests/integration/
├── weekend_agent_parity.rs      # WeekendAgent.bs stdout/files vs bash harness baseline
└── chess_news_frames.rs         # inner with-frames + choose + reasoning
```

| Property | Value |
|----------|-------|
| LLM | WireMock with recorded weekend-agent successful run |
| Workdir | copy `brainscript/examples/` + fixture vars |
| Assert | output files, exit 0, final `RESPOND` event |

**Parity milestone (HANDOVER §13):** identical stdout/output files as bash agents with mocked LLM, then optional live Ollama.

---

## 8. Layer 6 — Live Ollama (optional)

```bash
BRAIN_LIVE_OLLAMA=1 cargo nextest run -P live
```

| Property | Value |
|----------|-------|
| Model | config default or `BRAIN_TEST_MODEL` env |
| Purpose | smoke test local stack on Mac Studio |
| CI | **never** |
| Temperature | 0 for repeatability smoke; may add temp>0 exploratory profile separately |

---

## 9. WireMock Ollama fixtures

### 9.1 Layout

```text
tests/fixtures/ollama/<sequence_name>/
├── mounts.toml            # ordered responses
├── 01_chat_request.json   # optional request match hints
├── 01_chat_response.json  # Ollama /api/chat response body
├── 02_chat_response.json
└── ...
```

### 9.2 Recording workflow

1. Run agent once with `BRAIN_RECORD_OLLAMA=1` against real Ollama.
2. Write serialized requests/responses to `fixtures/ollama/`.
3. Hand-trim to minimal sequence; commit.
4. Use-case tests mount sequence by name.

### 9.3 FixtureProvider alternative

For unit tests without HTTP, implement `LlmProvider` that reads a scripted `Vec<ChatResponse>` — use in `brain-core` tests; WireMock for integration.

---

## 10. Nested ICM workdir fixtures

E2E scenarios that need a **mini ICM repo** (CONTEXT.md, areas, playbooks):

```text
tests/fixtures/workdirs/icm_minimal/
├── CONTEXT.md
├── AGENTS.md
├── brainscript/
│   └── Router.bs
└── notes/
    └── CONTEXT.md
```

Used by:

- Layer 3a use cases (`--workdir` pointing at copied tree)
- Layer 3b golden projects
- `brain-icm` index compiler tests

---

## 11. Implementation crates & modules

| Piece | Location |
|-------|----------|
| Daemon spawner | `brain-testkit::braind` |
| WireMock mounts | `brain-testkit::ollama_mock` |
| Disk diff | `brain-testkit::diff` |
| Event collector | `brain-testkit::events` |
| Use-case runner | `brain-testkit::use_case` |
| Golden runner | `brain-testkit::golden` (or `tests/golden/mod.rs` initially) |

### Minimal `UseCaseRunner` API

```rust
pub struct UseCaseCtx {
    pub workdir: PathBuf,
    pub socket: PathBuf,
    pub session_id: Option<String>,
    pub events: Vec<RunEvent>,
}

pub struct UseCaseRunner {
    braind: BraindFixture,
    mock: OllamaMock,
}

impl UseCaseRunner {
    pub fn replay(&mut self, ancestors: &[&str]) -> Result<UseCaseCtx>;
    pub fn run(&mut self, def: &UseCaseDef) -> Result<UseCaseCtx>;
}
```

---

## 12. nextest configuration

```toml
# src/.config/nextest.toml

[profile.default]
retries = 0
slow-timeout = "60s"

[profile.ci]
retries = 2
slow-timeout = "120s"

[profile.ci.junit]
path = "target/nextest/ci/junit.xml"

[profile.golden]
retries = 0
slow-timeout = "300s"
filter = 'test(test_golden_)'

[profile.live]
retries = 0
slow-timeout = "600s"
filter = 'test(test_live_)'
```

**Environment gates:**

| Env var | Effect |
|---------|--------|
| `BRAIN_LIVE_OLLAMA=1` | enable L6 tests |
| `BRAIN_UPDATE_GOLDEN=1` | rewrite golden/ trees |
| `BRAIN_RECORD_OLLAMA=1` | record WireMock fixtures |
| `BRAIN_TEST_MODEL` | override model for live/golden |

---

## 13. CI pipeline (GitHub Actions)

```yaml
# conceptual steps
- cd src && cargo fmt --check
- cargo clippy --workspace -- -D warnings
- buf lint proto
- cargo nextest run --profile ci
- brain check ../brainscript/examples/*.bs
# golden + live profiles: manual workflow_dispatch only
```

---

## 14. Cadence summary

| Layers | When |
|--------|------|
| L1–L2, L3a, L4–L5 | Every PR; `just test` locally |
| L3b golden | Pre-release; `just golden` |
| L6 live | Mac Studio smoke; weekly optional |
| Dogfood (informal) | Daily use on real ICM repos — not a gate |

---

## 15. What this doc does not cover

- Model-quality evaluation (routing accuracy, slot-fill benchmarks) — future LoCoMo-style eval harness
- MCP / IDE plugin testing
- Performance benchmarks (criterion) — add when hot paths identified
- Full QA orchestration script — future `just qa-full` composing golden + live

---

## 16. Traceability to source conversations

| Concept | Origin |
|---------|--------|
| Use-case tree, one command per test | ICM harness `dev/testing.md`, transcript d7f89ab0 |
| Ancestor replay without assertions | ICM "continuation tests" |
| WireMock fake LLM | ICM `fake_llm_via_wiremock.md` |
| Golden `project/actual/golden` | ICM `golden_fixture_layout.md` |
| Terminal + disk validation (no stdout golden file) | ICM `terminal_and_disk_validation.md` |
| Golden uses real model, temp=0 | ICM 3b + `agent_compiled_playbooks.md` |
| Fast 3a in normal `cargo test` | ICM `qa_on_demand_vs_full_flows.md` |
| Mock Ollama sequences | HANDOVER §10.5 |
| WeekendAgent parity | HANDOVER §13 |
| State-machine golden master (slow) | synthie transcript — optional nightly profile |

---

## 17. First tests to write (implementation order)

| Order | Test | Layer |
|-------|------|-------|
| 1 | parse `brainscript/examples/*.md` (`bs` blocks) | L1 |
| 2 | `compile_errors/` privilege corpus | L1 |
| 3 | BrainIR insta snapshots | L1 |
| 4 | `braind` health gRPC | L4 |
| 5 | `brain check` on examples (CLI) | L2 |
| 6 | `uc_001` empty workdir + `brain check` | L3a |
| 7 | WireMock `weekend_deterministic` run | L3a |
| 8 | `WeekendAgent` e2e mock | L5 |
| 9 | first golden `emit_plan` scenario | L3b |
| 10 | live smoke `BRAIN_LIVE_OLLAMA=1` | L6 |
