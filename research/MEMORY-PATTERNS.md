# Agent long-term memory — patterns, tools, and Rust stack

Synthesis for **brainstem** memory design. Complements [PATTERNS.md](PATTERNS.md) §5 (SQLite persistence) and harness repo notes ([harness-rs](repos/harness-rs.md), [openfang](repos/openfang.md), [moltis](repos/moltis.md)).

**Snapshot:** June 2026.

---

## 1. Why this matters for brainstem

Agents without memory are stateless function calls. brainstem already has:

- **Session state** in `braind` (vars, runs) — short-term / working memory
- **ICM** (`CONTEXT.md`, playbooks) — declarative procedural memory for *assistants*
- **BrainScript skills** — user-authored procedural memory

What's missing is a **durable, retrievable cross-session layer**: facts distilled from runs, semantic recall over past work, and compaction when context fills up. The field converged on a three-tier cognitive taxonomy; implementations differ mainly in **write path** (when/how to store), **read path** (retrieval), and **forgetting** (compaction, invalidation).

---

## 2. Memory taxonomy (theory)

Standard across MemGPT/Letta, LangMem, Mem0, Zep, Cognee surveys ([Zylos 2026](https://zylos.ai/research/2026-04-05-ai-agent-memory-architectures-persistent-knowledge/), [Paperclipped 2026](https://www.paperclipped.de/en/blog/ai-agent-memory-knowledge-graph/)):

| Type | Stores | Retrieval | brainstem analog |
|------|--------|-----------|------------------|
| **Working** | Current turn buffer, tool I/O, active vars | Always in context | BrainScript run state, gRPC session |
| **Episodic** | Ordered events — messages, tool traces, timestamps | Temporal / recency / keyword | Session logs, `--record` JSONL traces |
| **Semantic** | Declarative facts, preferences, entities | Vector similarity, graph traversal, hybrid | User facts, project conventions |
| **Procedural** | How to behave — rules, workflows, heuristics | Injected as system prompt / skills | `.bs` skills, ICM playbooks, `AGENTS.md` |

**Key insight:** procedural memory is usually **instructions**, not embeddings. Semantic/episodic benefit from external stores + RAG. Don't embed everything — decide per tier.

### OS paging metaphor (MemGPT)

[MemGPT paper](https://arxiv.org/abs/2310.08560) (now the **Letta** design pattern): treat the context window as RAM; external DB as disk. The LLM **pages** data in/out via tool calls (`archival_memory_search`, `core_memory_replace`, etc.). Good for agent-controlled recall; adds latency when the model over-pages.

### Context hierarchy (production consensus)

1. **In-context** — raw recent turns (ephemeral)
2. **Session compressed** — rolling summary / extracted facts (same session)
3. **Long-term store** — cross-session, vector ± graph ± FTS

[harness-rs `harness-compactor`](repos/harness-rs.md) handles tier 2; `Memory` trait + `MemorySynthesizer` handles tier 3 write path.

---

## 3. Write path — when and what to store

| Strategy | Who decides | Cost | Examples |
|----------|-------------|------|----------|
| **Log everything** | System | Storage ↑, retrieval noise ↑ | Raw JSONL session logs |
| **End-of-session synthesis** | Cheap LLM | 1 extra call/run | harness-rs `MemorySynthesizer` |
| **Per-turn extraction** | Main or side LLM | Highest quality, highest cost | Mem0, Zep ingestion |
| **Tool-gated** | Agent via function calls | Variable | Letta, LangMem hot path |
| **Background consolidation** | Async worker | Amortized | LangMem managers, Cognee `memify` |
| **Human / file declarative** | User | Zero runtime | ICM, CLAUDE.md, skills |

**brainstem sweet spot for v1:** end-of-run synthesis into atomic facts (harness-rs pattern) + optional FTS/vector recall. Defer always-on graph extraction.

### Atomic facts pattern (harness-rs)

After each session, a **cheap model** extracts 1–3 durable facts as JSON → append to JSONL or SQLite. Properties:

- Human-readable on disk (`cat`, `grep`)
- Version-controllable
- Fail-open: unparseable output → raw fallback entry

```rust
// Pattern from harness-rs examples — swap FileMemory for SQLite later
let mem: Arc<dyn Memory> = Arc::new(FileMemory::open("~/.brain/memory.jsonl")?);
let synth = MemorySynthesizer::new(mem.clone(), cheap_model).with_max_facts(3);
let loop_ = AgentLoop::new(model)
    .with_guide(MemoryGuide::new(mem.clone()).with_top_k(5))
    .with_hook(synth);
```

---

## 4. Read path — RAG for agent memory

RAG here means: **retrieve relevant memories before the LLM call**, inject into system or tool context.

### Retrieval stack (2026 production norm)

Hybrid beats pure vector on real agent benchmarks:

| Layer | Mechanism | Rust options |
|-------|-----------|--------------|
| **Keyword** | BM25 / FTS5 | SQLite FTS5, [tantivy](https://github.com/quickwit-oss/tantivy) |
| **Semantic** | Embedding cosine | sqlite-vec, Qdrant, LanceDB |
| **Graph** | Entity/edge traversal | External (Neo4j) or skip in v1 |
| **Fusion** | RRF, weighted merge | Hand-rolled (see nexo-rs K=60) |

**Reciprocal Rank Fusion** (nexo-rs ADR): score = Σ `1/(K + rank)`, K≈60. Merges keyword + vector lists without score normalization.

### Query construction

Don't always embed the last user message. Better queries:

- Current **task description** (BrainScript goal / skill name)
- Session summary + last turn
- Explicit `recall(query)` tool arg from the agent

### Temporal validity

Stale facts are the #1 production bug. Solutions:

- **Bi-temporal graphs** — Zep/Graphiti (`valid_at` / `invalid_at` on edges) — [paper](https://arxiv.org/abs/2501.13956)
- **Conflict detection on write** — Mem0 compares new facts to graph, merge/update
- **TTL + version tags** — simpler; re-synth overwrites with newer timestamp
- **Never delete, supersede** — keep audit trail, filter retrieval to `valid_now`

For brainstem v1: timestamp + optional supersession key beats building Graphiti.

---

## 5. Storage backends — decision matrix

| Backend | Ops burden | Scale | Hybrid | brainstem fit |
|---------|------------|-------|--------|---------------|
| **JSONL file** | None | Small | Keyword only (grep) | Dev / single-user v0 |
| **SQLite + FTS5** | None | ~100k rows | Keyword | **Default** — matches handover |
| **SQLite + sqlite-vec** | None | ~1M vectors | Keyword + semantic | **Recommended v1** — one file |
| **Qdrant** | Service or embedded | Large | Full hybrid | When sqlite-vec limits hit |
| **LanceDB** | Embedded lib | Local/edge | Good | Alternative embedded |
| **pgvector** | Postgres | Team/multi-tenant | SQL + vector | If you already run Postgres |
| **Neo4j + Graphiti** | Heavy | Enterprise temporal | Graph-native | Phase 2+ if relationships matter |

**SQLite hybrid** is the 2026 default for personal/single-machine agents ([Agents' Codex](https://agentscodex.com/posts/2026-05-08-production-agent-memory-sqlite-hybrid-long-context/), [nexo-rs ADR 0003](https://lordmacu.github.io/nexo-rs/docs/adr/0003-sqlite-vec.html)): structured episodic rows + FTS5 + vec0 virtual table in **one `.db` file**, WAL mode, single backup story.

---

## 6. Dedicated memory platforms (non-Rust)

Use as **reference architectures**, not dependencies.

### Mem0 — [mem0.ai](https://mem0.ai) · [paper](https://arxiv.org/abs/2504.19413)

- **Write:** LLM extraction + conflict detection per message pair
- **Store:** Vector + optional graph (Mem0g)
- **Scopes:** user / session / agent
- **Use when:** managed memory API, Python stack, incremental adoption
- **Install:** `pip install mem0ai`

```python
from mem0 import Memory
m = Memory()
m.add("User prefers Rust over Python for CLI tools", user_id="kasper")
results = m.search("what language for CLI?", user_id="kasper")
```

### Zep + Graphiti — [github.com/getzep/graphiti](https://github.com/getzep/graphiti) · [paper](https://arxiv.org/abs/2501.13956)

- **Write:** Incremental graph ingestion from conversations + structured data
- **Store:** Temporal knowledge graph (Neo4j/FalkorDB/Neptune) + vector indexes
- **Read:** BM25 + embedding + graph traversal, **no LLM at retrieval time**, sub-200ms P95 claimed
- **Use when:** temporal reasoning, fact invalidation, audit trails
- **Install:** `pip install graphiti-core` + graph DB; MCP server in repo for Cursor/Claude

### Letta (MemGPT pattern) — [github.com/letta-ai/letta](https://github.com/letta-ai/letta)

- **Write/read:** LLM-managed paging via tools (`core_memory_*`, `archival_memory_*`)
- **Tiers:** core (in-context) / archival (vector) / recall (message log)
- **Use when:** agent should autonomously decide what to remember
- **Note:** Python-first; pattern portable to Rust trait design

### LangMem — [docs](https://langchain-ai.github.io/langmem/)

- **Store:** LangGraph `BaseStore` (Postgres, SQLite, Redis, in-memory)
- **Types:** semantic profiles/collections, procedural prompt updates
- **Use when:** already on LangGraph
- **Hot path:** `create_manage_memory_tool` + `create_search_memory_tool`

### Cognee — [github.com/topoteretes/cognee](https://github.com/topoteretes/cognee) · [paper](https://arxiv.org/abs/2505.24478)

- **Write:** `add()` → `cognify()` (6-stage LLM pipeline → graph + vectors)
- **Maintain:** `memify()` prunes/reweights graph
- **Read:** 14 retrieval modes (vector, graph, hybrid)
- **Use when:** document-heavy knowledge, MCP integration, self-hosted graph
- **Install:** `pip install cognee`

---

## 7. Rust projects — memory implementations to study

| Project | Memory approach | Why read it |
|---------|-----------------|-------------|
| **[harness-rs](repos/harness-rs.md)** | `Memory` trait, JSONL, `MemorySynthesizer`, `harness-recall-sqlite` (FTS5), `harness-compactor` | Closest harness analog; trait boundary to copy |
| **[nexo-rs](https://github.com/lordmacu/nexo-rs)** | 3-tier: short LRU + long SQLite + optional sqlite-vec; hybrid RRF | Best **documented** sqlite-vec integration in Rust |
| **[opencode-memory](https://github.com/rajarshighoshal/opencode-memory)** | MCP server, SQLite + sqlite-vec, local llama.cpp embeddings | Single-binary local memory MCP pattern |
| **[openfang](repos/openfang.md)** | `openfang-memory` crate: SQLite + embeddings + compaction | Agent OS scale reference |
| **[moltis](repos/moltis.md)** | `memory` subsystem: sqlite + vectors in 59-crate workspace | Feature-complete but heavy |
| **[crabtalk](repos/crabtalk.md)** | Layer 3 `memory/` module | Layer boundary table |
| **[rig](https://github.com/0xPlaygrounds/rig)** | RAG primitives: embeddings, vector stores, agents | Rust-native RAG toolkit |

### nexo-rs memory config (reference)

```yaml
# memory.yaml — https://lordmacu.github.io/nexo-rs/docs/config/memory.html
long_term:
  backend: sqlite
  sqlite:
    path: ./data/memory.db
vector:
  enabled: true
  backend: sqlite-vec
  default_recall_mode: hybrid   # keyword | vector | hybrid
  embedding:
    provider: http              # OpenAI-compatible — works with Ollama
    base_url: http://localhost:11434/v1
    model: nomic-embed-text
    dimensions: 768
```

---

## 8. Rust crates — practical stack

### Embeddings (local-first)

| Crate | Role | Notes |
|-------|------|-------|
| **[fastembed](https://crates.io/crates/fastembed)** | Local ONNX embeddings | No API key; models from HF |
| **[rig-fastembed](https://crates.io/crates/rig-fastembed)** | fastembed → Rig `EmbeddingModel` | See `examples/vector_search_fastembed.rs` |
| **reqwest** + Ollama `/embeddings` | Remote/local HTTP | nexo-rs pattern; matches brainstem Ollama plan |

```toml
# Minimal local RAG stack
rig-core = "0.39"
rig-fastembed = "0.39"
fastembed = "4"
```

```rust
let client = rig_fastembed::Client::new();
let model = client.embedding_model(&FastembedModel::AllMiniLML6V2Q)?;
let embeddings = client.embeddings(&model)?
    .documents(vec!["fact one".into(), "fact two".into()])?
    .build().await?;
```

### Vector search

| Crate / project | Role |
|-----------------|------|
| **[sqlite-vec](https://crates.io/crates/sqlite-vec)** | vec0 virtual tables inside SQLite — **best for brainstem** |
| **[qdrant-client](https://crates.io/crates/qdrant-client)** | gRPC/HTTP to Qdrant server |
| **[lancedb](https://crates.io/crates/lancedb)** | Embedded columnar vectors |
| **rusqlite / sqlx** | FTS5 + structured memory rows |

### sqlite-vec + rusqlite (embedded pattern)

```rust
use rusqlite::{ffi::sqlite3_auto_extension, Connection};
use sqlite_vec::sqlite3_vec_init;

unsafe {
    sqlite3_auto_extension(Some(std::mem::transmute(sqlite3_vec_init as *const ())));
}
let db = Connection::open("brain-memory.db")?;
db.execute_batch(r#"
  CREATE VIRTUAL TABLE vec_memories USING vec0(
    memory_id TEXT PRIMARY KEY,
    embedding FLOAT[768]
  );
"#)?;
// Query: WHERE embedding MATCH ? ORDER BY distance LIMIT 5
```

Docs: [alexgarcia.xyz/sqlite-vec/rust](https://alexgarcia.xyz/sqlite-vec/rust.html)

### Full-text / hybrid

| Crate | Role |
|-------|------|
| **SQLite FTS5** | Built-in keyword recall |
| **[tantivy](https://crates.io/crates/tantivy)** | Standalone BM25 if not using SQLite FTS |

### RAG orchestration

| Crate | Role |
|-------|------|
| **[rig-core](https://crates.io/crates/rig-core)** | Embeddings, vector stores (Qdrant, LanceDB, in-memory), agents |
| **[llm-chain](https://crates.io/crates/llm-chain)** | Chains + tools (older; less active than rig) |

Rig vector store integrations: in-memory for tests, Qdrant/LanceDB for scale — [rig repo `rig-integrations/`](https://github.com/0xPlaygrounds/rig/tree/main/rig-integrations).

---

## 9. Compaction & context budget

Long sessions need **forgetting** without losing durable facts:

| Technique | Where seen | Mechanism |
|-----------|------------|-----------|
| **Progressive compaction** | harness-rs `harness-compactor` | Summarize oldest turns, keep recent raw |
| **Observational memory** | Industry pattern 2025 | Timestamped structured notes vs free-text summary |
| **Final synthesis on budget** | harness-rs | Force memory extract when token budget exhausted |
| **ICM declarative trim** | brainstem | Human curates what stays in CONTEXT.md |

Order of operations for a run nearing context limit:

1. Compact in-session transcript (reversible summary in session store)
2. Fire `MemorySynthesizer` → persist atomic facts to long-term store
3. Drop compacted turns from working context
4. `MemoryGuide` re-injects top-K relevant facts on next turn

---

## 10. Benchmarks & evaluation

| Benchmark | Tests | Notes |
|-----------|-------|-------|
| **LoCoMo** | Multi-session conversational recall | 35 sessions, temporal + multi-hop Qs |
| **LongMemEval** | Cross-session synthesis, temporal reasoning | Zep strong; methodology disputes exist |
| **DMR** (Deep Memory Retrieval) | Memory retrieval accuracy | Zep 94.8% vs MemGPT 93.4% in paper |

Until you have app-specific evals, track: **recall@k** on seeded facts, **staleness rate** (retrieved invalidated facts), **tokens saved** vs full-context baseline.

---

## 11. Security & ops (don't skip)

- **Memory poisoning** — untrusted content in RAG context; validate write sources
- **PII** — encrypt at rest (Atuin pattern); scope recall by owner/session
- **Model swap** — changing embedding model requires **reindex** (nexo-rs documents this explicitly)
- **Backup** — SQLite single-file = copy `brain-memory.db`; JSONL = git-friendly but not semantic
- **GDPR delete** — need row-level delete + vec index rebuild

---

## 12. Recommendations for brainstem

Prioritized, aligned with [HANDOVER](../design/HANDOVER.md) and existing SQLite plan.

### v1 — do now

1. **`Memory` trait in `brain-core`** — `store(fact)`, `recall(query, k)`, `list(since)` — mirror harness-rs; backends swappable.
2. **SQLite episodic log** — sessions/runs already planned; add `memories` table (text, tags, ts, source_run_id, superseded_by).
3. **FTS5 on memories** — keyword recall, zero new deps.
4. **End-of-run synthesizer** — optional Ollama cheap model → atomic facts; gated by BrainScript privilege.
5. **MemoryGuide equivalent** — at run start, inject top-K FTS hits into context assembly (not full RAG yet).

### v1.1 — semantic recall

6. **sqlite-vec** in same DB — `vec_memories` virtual table; embed via Ollama `nomic-embed-text` or fastembed.
7. **Hybrid recall** — FTS5 + vec, RRF fusion; `recall_mode` in BrainScript or daemon config.
8. **`brain memory` CLI** — list, search, export, reindex (doctor checks embedding dims).

### defer

- Knowledge graphs (Graphiti/Cognee) — until relationship queries are a product requirement
- Managed Mem0/Zep — external service contradicts local-first brainstem
- Qdrant server — until sqlite-vec outgrows single-machine scale
- LLM-managed paging (Letta-style) — BrainScript control flow is the procedural layer

### Crate split (when memory grows)

```
brain-core/
  memory/
    traits.rs      # Memory, EmbeddingProvider
    sqlite.rs      # episodic + FTS5
    vector.rs      # sqlite-vec (feature = "vector")
    synthesize.rs  # post-run distillation
    guide.rs       # recall → context injection
    fusion.rs      # RRF hybrid
```

Feature-gate `vector` so CI/default builds stay lean.

---

## 13. Reading order

| # | Resource | Why |
|---|----------|-----|
| 1 | [harness-rs memory section](https://github.com/liliang-cn/harness-rs#6-open-long-term-memory-your-harness-your-memory) | Trait + synthesizer + JSONL — copy the API shape |
| 2 | [nexo-rs vector docs](https://lordmacu.github.io/nexo-rs/docs/memory/vector.html) | sqlite-vec + hybrid RRF in Rust |
| 3 | [MemGPT paper](whitepapers/memgpt.pdf) · [summary](whitepapers/memgpt.md) | OS paging mental model |
| 4 | [Zep/Graphiti paper](whitepapers/zep-graphiti.pdf) · [summary](whitepapers/zep-graphiti.md) | Temporal validity + hybrid retrieval theory |
| 5 | [Mem0 paper](whitepapers/mem0.pdf) · [summary](whitepapers/mem0.md) | Extraction + conflict detection pipeline |
| 6 | [Cognee paper](whitepapers/cognee-kg-llm.pdf) · [summary](whitepapers/cognee-kg-llm.md) | KG↔LLM interface tuning |
| 7 | [sqlite-vec Rust guide](https://alexgarcia.xyz/sqlite-vec/rust.html) | Embedded vector SQL |
| 8 | [rig vector search examples](https://github.com/0xPlaygrounds/rig/tree/main/examples) | End-to-end Rust RAG |
| 9 | [LangMem concepts](https://langchain-ai.github.io/langmem/concepts/conceptual_guide/) | Semantic/episodic/procedural taxonomy |
| 10 | [opencode-memory](https://github.com/rajarshighoshal/opencode-memory) | Local MCP memory server reference |
| 11 | [Zylos memory survey](https://zylos.ai/research/2026-04-05-ai-agent-memory-architectures-persistent-knowledge/) | Broad landscape (Python-heavy but thorough) |

---

## 14. brainstem mapping

| Concern | Reference | brainstem target |
|---------|-----------|------------------|
| Trait boundary | harness-rs `Memory` | `brain-core::memory::Memory` |
| Cheap synthesis | `MemorySynthesizer` | post-run hook in VM / `braind` |
| Recall injection | `MemoryGuide` | context assembly in agent loop |
| Compaction | `harness-compactor` | session transcript manager |
| SQLite + vectors | openfang-memory, nexo-rs | `brain-memory.db` in XDG data dir |
| Declarative memory | ICM, skills | keep separate from episodic store |
| Privilege gate | OpenFang capability gates | compile-time BrainScript checks on `memory.write` |
