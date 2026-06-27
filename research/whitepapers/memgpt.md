# MemGPT: Towards LLMs as Operating Systems

arXiv:2310.08560 · Charles Packer, Sarah Wooders, Kevin Lin, Vivian Fang, Shishir G. Patil, Ion Stoica, Joseph E. Gonzalez · 2023 · https://arxiv.org/abs/2310.08560

## Most important point

MemGPT’s core insight for agent memory design is to treat the LLM context window as **main memory (RAM)** and all durable state as **external storage (disk)**, with the agent—not the harness—deciding what to page in and out via function calls under OS-style **memory-pressure interrupts**; this yields unbounded effective context from a fixed-window model by combining a tiered store (hot working facts, rolling chat queue, archival/recall databases), self-directed read/write tools, and multi-step function chaining, instead of scaling context length or passively stuffing retrieved chunks into every prompt.

## Summary

### Problem

- Transformer LLMs have fixed, expensive context windows; extending them is quadratic in cost and models still under-use long contexts (“lost in the middle”).
- Long conversations and large documents exceed practical input limits, breaking consistency, personalization, and multi-hop reasoning.
- Passive RAG that pre-fills context does not scale when corpora or histories vastly exceed window size.

### Architecture

- **Virtual context management**: OS-inspired illusion of infinite context on top of a finite-window LLM processor.
- **Main context** (in-window prompt tokens), split into:
  - **System instructions** — static control-flow and tool schemas.
  - **Working context** — fixed-size read/write block for distilled facts (persona, user prefs).
  - **FIFO queue** — recent messages, tool I/O, system alerts; index 0 holds a **recursive summary** of evicted turns.
- **External context** (out-of-window):
  - **Recall storage** — full message history; searchable and re-injectable into the queue.
  - **Archival storage** — arbitrary-length text objects (documents, embeddings DB); vector search in experiments (PostgreSQL + pgvector).
- **Queue manager** — appends events, triggers inference, enforces eviction, writes to recall storage.
- **Function executor** — parses LLM outputs as tool calls, runs memory ops, feeds results back into context (closed feedback loop).

### Key mechanisms

- **Memory-pressure alerts** at ~70% context: system warns the LLM to persist important queue content to working context or archival before flush.
- **Queue flush** at 100%: evict ~50% of FIFO messages, roll them into recursive summary; evicted text remains in recall storage and is retrievable by search.
- **Self-directed paging**: LLM autonomously calls functions to search, append, replace, and paginate external data into main context—no user intervention.
- **Event-driven control flow**: user messages, system alerts (memory pressure, upload complete), and scheduled interrupts all trigger inference.
- **Function chaining** (`request_heartbeat=true`): agent runs multiple tool steps before yielding to the user—enables multi-page retrieval and nested lookups.
- **Pagination on retrieval**: search results are bounded per call so paging cannot overflow the window.

### Evaluation results

- **Deep Memory Retrieval (DMR)** on augmented Multi-Session Chat: MemGPT sharply beats fixed-context baselines (e.g. GPT-4 32.1% → 92.5% accuracy; GPT-4 Turbo 35.3% → 93.4%).
- **Conversation opener (engagement)**: generated openers match or exceed human gold on persona-similarity metrics by drawing on stored working context.
- **Multi-document QA** (Wikipedia retriever–reader): MemGPT accuracy stays flat as effective document count grows; truncation baselines degrade; performance tied to retriever quality and agent willingness to keep paging.
- **Nested key–value retrieval**: MemGPT + GPT-4 completes multi-hop UUID chains where raw GPT-4/3.5 collapse beyond 1–2 nesting levels; weaker function-calling models (GPT-3.5) limit gains.
- Best results with strong tool-use models (GPT-4); GPT-4 Turbo + MemGPT sometimes underperforms GPT-4 + MemGPT on nested KV.

### Limitations

- **Retriever ceiling**: embedding search quality caps document QA; agent often stops paging before exhausting results.
- **Model dependence**: requires reliable function calling and instruction-following; weak models fail the control loop.
- **Latency and cost**: each page/search is an extra inference cycle; agent-controlled paging can over-fetch.
- **No learned memory policy**: eviction thresholds, summary quality, and tool discipline are hand-tuned, not optimized.
- **Evaluation scope**: two domains (chat, doc QA); no production-scale latency, consistency-under-adversarial-input, or concurrent-session study.
- **Baselines get lossy summaries** while MemGPT gets full history via search—comparison favors active paging when search works.

### brain-cli relevance

- Direct blueprint for **tier-3 memory** in brain-cli: working = session vars + hot facts; recall = JSONL/`--record` traces; archival = SQLite/vector store for docs and cross-session facts (see [MEMORY-PATTERNS.md](../MEMORY-PATTERNS.md)).
- **braind** can play Queue Manager: inject memory-pressure events, run compaction (recursive summary + fact extraction), flush FIFO to durable recall without dropping data.
- **BrainScript skills / ICM** map to read-only system instructions; **working context** maps to agent-editable core memory (replace/append tools)—distinct from procedural playbooks.
- **Function chaining** aligns with multi-step harness loops; `request_heartbeat` ≈ internal tool loop before user-visible reply.
- **brain-cli sweet spot**: adopt OS paging *metaphor* and explicit tiers, but prefer **harness-driven synthesis** (end-of-run fact extraction, harness-rs `MemorySynthesizer`) for writes unless the agent truly needs interactive paging; use MemGPT-style **search + pagination** for read path over large recall/archival stores.
- **Defer** full Letta-style always-on self-editing in v1: higher latency, model must manage pressure correctly; start with deterministic compaction hooks + optional agent search tools.
- **Recall storage.search** pattern informs gRPC APIs for semantic/FTS recall over past runs; **archival_storage** informs document-ingest paths for long ICM/research corpora.
