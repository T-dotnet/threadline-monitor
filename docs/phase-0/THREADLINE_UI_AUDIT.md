# Threadline Style Guide, shared UI, and Storybook audit

Date: 26 November 2026

Status: Complete before Phase 1 visual implementation

## Sources inspected

- Live Threadline Style Guide at `https://threadline-nav-5-4a.vercel.app/style-guide`.
- Navigator repository at commit `692f4468edccf83340d978d9978218a675465763`.
- `packages/ui` source, package boundary, component documentation, and shared tokens.
- Storybook configuration, foundations stories, shared UI state stories, audit findings, and designer onboarding.

No Yonder source, screenshot, or proprietary asset was obtained or inspected.

## Design authority observations

| Area | Current Threadline rule |
|---|---|
| Colour | Semantic emerald and neutral tokens. Live guide shows heading `#0B4636`, mid green `#108560`, light green `#E6F4ED`, off white `#F5F7F6`, dark slate `#0A1F1B`, and muted text `#52635D` |
| Typography | Fraunces Light 300 for display headings; Inter Light 300 for product headings; Inter Regular 400 for body; Inter Medium 500 for labels and controls |
| Spacing | 4-point rhythm using 4, 8, 12, 16, 24, 32, 48, and 64 |
| Radius | Inputs use 12 px; feature surfaces use asymmetric corners; pills use full radius. Large rounded corners are not applied to every card |
| Elevation | Borders provide normal structure. Premium shadow is reserved for overlays and important raised surfaces |
| Buttons | One primary action per decision area; secondary and tertiary treatments support reversible actions; destructive actions remain explicit |
| Icons | Lucide is the shared icon library. Icons support meaning and accessible labels rather than replacing text indiscriminately |

## Shared UI findings

`packages/ui` is a pure presentational React package with no Next.js, Supabase, Stripe, or application business logic. It ships TypeScript source and is already rendered by Vite in Storybook, which makes selective Monitor-owned ports technically suitable. Navigator uses deep-path imports and deliberately has no package barrel.

The first practical Monitor subset is:

1. `theme.css` semantic tokens, reconciled to the live Style Guide.
2. `typography.tsx`, `page.tsx`, and section hierarchy primitives.
3. `button.tsx` plus `button-styles.ts`.
4. `input.tsx`, `label.tsx`, `select.tsx`, and `textarea.tsx`.
5. `card.tsx` and `surface-panel.tsx`, using role-appropriate geometry.
6. `badge.tsx` and a Monitor-specific status mapping rather than copying parent-only status language blindly.
7. `tabs.tsx`, retaining roving focus and arrow-key behavior.
8. `modal.tsx`, retaining focus trap, inert background, focus restoration, reduced-motion handling, and semantic labelling.
9. `question-option.tsx` for future collection flows.

Monitor may adapt these sources to avoid unnecessary Navigator application dependencies, but visual semantics and interaction behavior must remain consistent. Every implemented port needs its exact origin, commit, blob SHA, modifications, and date in the IP provenance register.

## Storybook findings

Storybook is a viewer over both the real shared primitives and Navigator product components. It renders without backend environment variables and provides mobile, tablet, and desktop viewports, theme switching, and headless Chromium interaction tests.

The inspected shared story covers button variants and states, icon buttons, typography variants, badge variants, card variants, modal geometries, tabs, questionnaire options, disclosure, and resource cards. The foundations story renders theme tokens and the Lucide inventory.

The Storybook audit is useful but not perfect. The recorded audit reached 44 of 45 own components with registered stories, while its inventory was stale and one control-definition gap remained. Most reported design-system health findings were a known PDF-template false positive, with a small number of real raw-colour warnings. Monitor must therefore use the live Style Guide and component source as authority, not assume every Storybook audit number is current.

## Drift found before Phase 1

The pinned Navigator theme uses primary `#0E7A58`, while the live Style Guide shows mid green `#108560`. The live Style Guide wins for Monitor. The existing stashed Phase 1 draft also overuses symmetric rounded cards and does not yet include the shared typography, page, select, textarea, accessible tabs, or modal contracts.

Before restoring visual implementation, the Phase 1 draft must:

1. Replace ad hoc primitives with the approved Monitor-owned subset.
2. Align semantic tokens to the live Style Guide and document the token reconciliation.
3. Use asymmetric feature surfaces selectively and structural borders by default.
4. Load Fraunces and Inter through a Vite-compatible, licence-reviewed approach with resilient fallbacks.
5. Add isolated state coverage for the ported components and browser checks at mobile and desktop widths.
6. Preserve visible focus, keyboard use, reduced motion, forced colours, semantic labels, and non-colour status cues.

No Phase 1 UI should be presented for review until these corrections pass.
