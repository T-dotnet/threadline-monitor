# ADR-0002: Application architecture

Status: Proposed

Use React 19, Vite 8, TypeScript, Tailwind 4, Cloudflare Worker, and an independent Supabase project in a single small repository. Avoid a Turborepo until multiple independently versioned applications exist.

This keeps the SNAP-5 deployment simplicity while allowing approved Navigator UI primitives to be adapted without taking on Navigator's Next.js application architecture.

