//! # brain-core
//!
//! Shared runtime primitives for the Brain harness (braind + brain CLI).
//!
//! **Architecture:** see [`design/HANDOVER.md`](../../design/HANDOVER.md).
//!
//! Bootstrap crate — will split into workspace crates (`brainstem`, `braind`, `brain-script`, …)
//! per Phase 1 in the handover.

/// Crate version (matches `Cargo.toml`).
pub const VERSION: &str = env!("CARGO_PKG_VERSION");

/// Protobuf API version this build targets.
pub const PROTO_VERSION: &str = "v1";

/// BrainIR schema version for compiled `.bs` artifacts.
pub const BRAIN_IR_VERSION: &str = "1";

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn version_is_non_empty() {
        assert!(!VERSION.is_empty());
    }
}
