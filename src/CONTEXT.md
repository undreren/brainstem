# Src

All code artifacts for brain-cli live here — Rust crates, protobuf sources, generated output, and tests. **Not a second repo:** this tree is the implementation root; the repository root is ICM navigation and design docs only.

**Build:** `cd src && cargo build && cargo test`

## Folder structure

```text
src/
├── CONTEXT.md
├── Cargo.toml
├── src/
│   └── lib.rs
└── proto/
    └── brain/
        └── v1/
            └── harness.proto
```

## Contents

| Path | Description |
|------|-------------|
| [Cargo.toml](Cargo.toml) | Rust package root (`brain_core` bootstrap). |
| [src/lib.rs](src/lib.rs) | Bootstrap library entrypoint. |

## Areas

| Title | Path | Role |
|-------|------|------|
| Proto | [proto/](proto/CONTEXT.md) | gRPC protobuf API (`brain.v1`); codegen input for Rust. |
