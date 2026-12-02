# ADR-0003: UI reuse boundary

Status: Proposed

Monitor owns its UI source. It may port approved atomic primitives and tokens from Navigator at a pinned commit after written reuse permission is recorded. It will not import Navigator as a live dependency, copy product-specific pages, or use the design-system archive as production source.

