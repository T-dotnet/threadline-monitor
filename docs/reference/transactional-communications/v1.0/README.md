# Threadline Monitor transactional email system, version 1.0

28 November 2026. This is an implementation-ready restyle of every existing Monitor transactional email and SMS. No new triggers, templates, recipients or workflows are introduced, and nothing has been sent.

**Start with `gallery.html`.** It shows every template in one place, with desktop, mobile, evaluation-banner and plain-text views. Open it in any browser.

| Folder or file | Contents |
|---|---|
| `gallery.html` | Visual review of all 20 email templates and 8 SMS messages |
| `docs/01_INVENTORY_AND_FINDINGS.md` | The complete inventory, how dispatch works and 10 implementation findings |
| `docs/02_DESIGN_SYSTEM.md` | Tokens, components, writing rules and technical rules |
| `docs/03_CODEX_IMPLEMENTATION.md` | Step-by-step instructions and tests for Codex |
| `templates/<key>/` | `body.html` (the `html_template` fragment), `body.txt` (the `body_template` plain-text alternative), `email.html` and `email.evaluation.html` (complete documents with `{{variables}}`) and `meta.json` |
| `auth/` | Supabase Auth Confirm signup and Reset password templates (Go template syntax) and their text versions |
| `previews/` | Desktop (760 px), mobile (375 px at 2x) and images-off renders for every template |
| `registers/` | Subject and preview-text register, template-variable and trigger mapping, SMS copy register with character counts, inventory JSON |
| `sql/` | A draft migration inserting version 2 of each existing template (not applied) |
| `assets/` | The cropped 3x email logo PNG to add at `public/logo/threadline-email-logo.png` |
| `reference/` | The layout reference HTML, the content source (`templates.py`) and the generator (`build.py`) |

**Baseline:** `goal-d3-the-thread` at `3fddb3e`.
