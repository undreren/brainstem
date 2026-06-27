# Zep: A Temporal Knowledge Graph Architecture for Agent Memory

**arXiv:** [2501.13956](https://arxiv.org/abs/2501.13956) · **Authors:** Preston Rasmussen, Pavlo Paliychuk, Travis Beauvais, Jack Ryan, Daniel Chalef (Zep AI) · **Year:** 2025 · **Link:** https://arxiv.org/abs/2501.13956

## Most important point

Agent memory for production systems should be a **bi-temporal knowledge graph** that keeps raw episodic traces while continuously extracting, deduplicating, and **invalidating** semantic facts over time—not a static vector index or rolling summary. Graphiti’s core insight is that conversational memory is inherently dynamic: facts change, contradict earlier statements, and must be retrieved with both **when they were true** (validity timeline *T*) and **when the system learned them** (transaction timeline *T′*). Hybrid retrieval over episodes, entities, facts, and community summaries—combining BM25, embeddings, and graph BFS—lets agents answer long-context questions with ~1.6k tokens instead of full 115k-token histories, with large accuracy and latency wins on temporal and multi-session tasks.

## Summary

### Problem

- LLM agents need memory beyond static RAG corpora: continuously evolving conversation history, business data, and cross-session context that cannot fit in context windows.
- Existing RAG focuses on static documents; MemGPT-style paging helps but does not model **changing facts**, **temporal reasoning**, or **structured synthesis** of heterogeneous inputs.
- Benchmarks like Deep Memory Retrieval (DMR) are too small and fact-retrieval-heavy to reflect enterprise use (authors show full-context baselines already match or beat specialized systems on DMR).

### Architecture (Graphiti)

- **Zep** is a production memory-layer service; **Graphiti** is its temporally aware KG engine (Neo4j-backed).
- Graph **G = (N, E, φ)** with three hierarchical subgraphs:
  - **Episode subgraph (*Gₑ*):** non-lossy raw inputs (message, text, JSON) with reference timestamps; episodic edges link episodes to extracted entities.
  - **Semantic entity subgraph (*Gₛ*):** resolved entity nodes and fact edges (relationships); supports hyper-edge-style multi-entity facts.
  - **Community subgraph (*G*c):** clusters of strongly connected entities with map-reduce summaries and embedded community names (GraphRAG-inspired).
- Mirrors cognitive **episodic vs semantic** memory; communities provide global/domain-level structure.

### Key mechanisms

- **Bi-temporal model:** timeline *T* (event chronology) and *T′* (ingestion/transaction order). Each fact edge stores `t_valid`, `t_invalid` (*T*) and `t′_created`, `t′_expired` (*T′*).
- **Ingestion pipeline (per message):** entity extraction (last *n*=4 messages context + reflection) → hybrid candidate search (cosine + FTS) → LLM entity resolution → fact extraction → fact dedup (scoped to same entity pairs) → temporal extraction from reference timestamp → **edge invalidation** when new facts contradict overlapping temporal ranges.
- **Communities:** label propagation (dynamic single-step extension on new nodes; periodic full refresh) rather than Leiden—for lower latency and LLM cost.
- **Retrieval *f(α) = χ(ρ(ϕ(α)))*:**
  - **Search *ϕ*:** cosine similarity, BM25 (Lucene/Neo4j), and BFS (optionally seeded from recent episodes).
  - **Rerank *ρ*:** RRF, MMR, episode-mention frequency, graph-distance from centroid, or cross-encoder LLM scoring.
  - **Construct *χ*:** formatted context with facts (including date ranges), entity summaries, community summaries (~1.6k tokens in evals).
- Graph writes use **predefined Cypher**, not LLM-generated queries, to limit hallucination.

### Evaluation results

- **DMR (500 conversations, ~60 messages each):** Zep 94.8% (gpt-4-turbo) vs MemGPT 93.4%; 98.2% (gpt-4o-mini) vs full-context 98.0%. Authors argue DMR is inadequate—conversations fit in modern context windows.
- **LongMemEval-s (~115k tokens/conversation, six question types):**
  - gpt-4o-mini: 63.8% vs full-context 55.4%; latency 3.20s vs 31.3s (~90% reduction); context ~1.6k vs 115k tokens.
  - gpt-4o: 71.2% vs 60.2%; latency 2.58s vs 28.9s.
  - Largest gains: single-session-preference, multi-session, temporal-reasoning; knowledge-update improves mainly with gpt-4o.
  - **Regression:** single-session-assistant questions (−9% to −18% depending on model).
- MemGPT could not be evaluated on LongMemEval (no direct history ingestion). Models: BGE-m3 embeddings/reranking; gpt-4o-mini for graph construction.

### Limitations

- Vendor paper; Zep is a commercial hosted service—reproducibility depends on their APIs and notebooks.
- Per-turn LLM extraction/resolution/invalidation is **costly** at scale; community maintenance still needs periodic refresh.
- Weaker models struggle with temporal metadata in retrieved context; assistant-origin fact recall can regress vs full context.
- No benchmark yet for **conversation + structured business data** fusion; episodic↔semantic bidirectional citation not evaluated.
- DMR comparison is marginal; real differentiation shows only on long-context benchmarks.

### brain-cli relevance

- Validates the taxonomy in [MEMORY-PATTERNS.md](../MEMORY-PATTERNS.md): separate **episodic** (raw traces/JSONL) from **semantic** (atomic facts) with explicit **invalidation** when user state changes—do not treat memory as append-only embeddings.
- **Bi-temporal fields** (`valid_at` / `invalid_at` plus ingestion time) are the right schema extension if brain-cli moves beyond harness-rs-style end-of-run synthesis; critical for preferences, project status, and “what changed since last session.”
- **Hybrid retrieval** (FTS + vectors + graph proximity/BFS) aligns with brain-cli’s SQLite + sqlite-vec roadmap without requiring Neo4j on day one; community summaries are a later tier for project-wide condensation.
- **Deferred for v1:** Graphiti’s per-message LLM ingestion pipeline is high cost; brain-cli’s sweet spot remains end-of-run `MemorySynthesizer` + optional hybrid recall, adopting Zep’s temporal fact model and invalidation logic incrementally.
- **Retrieval API shape** (*search → rerank → construct context string*) maps cleanly onto a `Memory` trait + `MemoryGuide` in the harness; episode-seeded BFS parallels “recent session + related entities” recall.
- LongMemEval-s is a better evaluation target than DMR when benchmarking brain-cli memory against full-context baselines.
