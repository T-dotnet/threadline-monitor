# ADR-0004: Integration boundary

Status: Accepted

All external exchange uses a versioned contract, adapter, explicit consent, staged patient matching, idempotency, and audit. Monitor never reads another product's database directly and never shares credentials or tables with a reference product.

