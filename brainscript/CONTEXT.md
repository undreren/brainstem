# BrainScript

BrainScript (`.bs`) — agent programming language with cognition primitives (`choose`, `reasoning`, `escalate`, `with`). Examples live here; language spec evolves in `design/HANDOVER.md` §4.

## Folder structure

```text
brainscript/
├── CONTEXT.md
└── examples/
    ├── WeekendAgent.bs
    └── ChessNewsAgent.bs
```

## Contents

| Path | Description |
|------|-------------|
| [examples/WeekendAgent.bs](examples/WeekendAgent.bs) | Procedural weekend countdown (deterministic skill). |
| [examples/ChessNewsAgent.bs](examples/ChessNewsAgent.bs) | Multi-agent lichess scanner with inner PostSummarizer. |
