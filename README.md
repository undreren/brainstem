# brainstem

**CLI + daemon + BrainScript runtime** for local agent harnesses. The always-on core (`braind`) runs agents; the thin client (`brain`) is the face.

ICM project for design, research, language examples, and Rust implementation under [`src/`](src/CONTEXT.md).

Read **[design/HANDOVER.md](design/HANDOVER.md)** before contributing.

```bash
cd src && cargo test && cargo build
```

| Name | What |
|------|------|
| **brainstem** | Project / repo |
| **`brain`** | CLI binary |
| **`braind`** | Daemon binary |
| **BrainScript** | Agent language (`.bs` / fenced blocks in `.md`) |

Status: **bootstrap** — architecture and proto defined; runtime not yet implemented.
