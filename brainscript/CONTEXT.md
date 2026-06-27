# BrainScript

BrainScript (`.bs`) — agent programming language with cognition primitives (`choose`, `reasoning`, `escalate`, `with`). Reference programs live here as **markdown with fenced `bs` blocks**; language spec evolves in `design/HANDOVER.md` §4.

**Convention:** each example is a `.md` file; the runnable program is the single ` ```bs ` fenced block. `brain check` / `brain run` accept either a `.bs` path or a `.md` path (extract block) once the compiler ships.

## Folder structure

```text
brainscript/
├── CONTEXT.md
└── examples/
    ├── WeekendAgent.md
    └── ChessNewsAgent.md
```

## Contents

| Path | Description |
|------|-------------|
| [examples/WeekendAgent.md](examples/WeekendAgent.md) | Procedural weekend countdown (deterministic skill). |
| [examples/ChessNewsAgent.md](examples/ChessNewsAgent.md) | Multi-agent lichess scanner with inner PostSummarizer. |
