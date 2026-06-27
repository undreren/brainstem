# Proto

Protobuf definitions for the brainstem ↔ braind gRPC interface. Lives under the code root (`src/proto/`). Codegen targets a future `brain-proto` crate inside `src/crates/`.

## Folder structure

```text
proto/
├── CONTEXT.md
└── brain/
    └── v1/
        └── harness.proto
```

## Contents

| Path | Description |
|------|-------------|
| [brain/v1/harness.proto](brain/v1/harness.proto) | v1 services: Daemon, Session, Compile, Run, Stream. |
