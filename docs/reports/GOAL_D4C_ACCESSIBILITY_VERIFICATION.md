# Goal D4C accessibility verification

Date: 28 November 2026

Status: Engineering verification passed. No formal accessibility conformance claim is made.

## Scope and method

The existing local Google Chrome installation was driven through the Chrome DevTools Protocol against a local Vite server. The harness rendered actual Monitor components with representative synthetic state and introduced no new package or hosted write.

Eight browser cases covered family, clinician, teacher and administrator experiences, review preparation, report history, The Thread and measurement presentation at a 640 CSS-pixel viewport representing reflow expected for a 1280-pixel display at 200% zoom. Mobile cases used a 390 by 844 viewport.

For every case the harness checked:

- rendered axe-core rules, including colour contrast;
- sequential Tab focus and rendered focus indicators;
- accessible names, labels, headings and landmarks through axe-core;
- horizontal overflow and responsive reflow;
- mobile family and teacher forms;
- review preparation, report controls, measurement presentation and Connected Products.

The machine-readable record is `output/goal-d4c/accessibility-browser-verification.json`. Eight representative screenshots are stored under `docs/screenshots/goal-d4c/`.

## Result

All eight browser cases passed with:

- zero critical or serious rendered violations;
- zero horizontal-overflow failures;
- working sequential keyboard focus wherever interactive controls were present;
- visible focus indicators on every control reached by keyboard;
- no detected label, name or landmark failure in the final harness;
- responsive family and teacher views at 390 pixels;
- responsive family measurement presentation at the 200% reflow-equivalent viewport.

The initial rendered audit identified insufficient contrast for 12-pixel emerald eyebrow text on the workspace background. The family, clinician and administrator eyebrow labels now use the approved dark heading token. The final audit passed.

Existing jsdom axe suites for operations, Connected Products and Thread visualisation also passed in the cumulative 228-test application run.

## Exceptions and specialist dependencies

See `GOAL_D4C_ACCESSIBILITY_EXCEPTIONS.csv`. The remaining work is assurance and human evaluation, not an identified independently achievable application defect:

1. No NVDA, JAWS, VoiceOver or TalkBack manual session has been completed.
2. No representative disabled-user evaluation has been completed.
3. Generated PDFs have not undergone formal PDF/UA validation with specialist tooling and human reading-order review.
4. Browser automation does not establish WCAG conformance across every state, browser, operating system or assistive technology.
5. Digital exclusion, language access and non-digital fallback remain broader product and service-design dependencies under requirement 10.13.

## Boundary

This verification supports canonical requirement 13.17 at its stated engineering acceptance boundary. It does not certify WCAG conformance, approve real clinical use or remove accessibility from production release governance.
