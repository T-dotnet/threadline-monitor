# 2. Threadline email design system

Radical simplicity on the surface. Each email has one purpose, one heading and at most one action. The recipient should know within two lines why it arrived and what to do.

## 2.1 Tokens

Taken from Monitor's theme (`src/ui/theme.css`). The hosted style guide at `threadline-nav-5-4a.vercel.app/style-guide` is a client-rendered page and could not be read by the tools used here, so the Monitor theme is the authority for these values.

| Token | Value | Use |
|---|---|---|
| primary | `#108560` | Button (white text 4.6:1), links |
| primary-light | `#e6f4ed` | Secure-link panel |
| heading | `#0b4636` | Headings, Living Line parent strand |
| text | `#1f2937` | Body text |
| muted | `#52635d` | Notes, safety line, footer (contrast 6.4:1 on white, 5.9:1 on the page background) |
| background | `#f5f7f6` | Page |
| line | `#d7e0dc` | Card border, divider |
| child, school, clinician strands | `#24966f`, `#285d72`, `#8a5b16` | Living Line only |
| warning and warning-light | `#8a5a1f`, `#fbefd9` | Evaluation banner only |

**Type.** Headings use `Fraunces, Georgia, 'Times New Roman', serif` at 26 px, weight 400. Body text uses `Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif` at 16 px with line height 1.6. Notes are 14 px. No web fonts are loaded, so Fraunces and Inter appear only where they are installed, and the fallbacks are chosen to keep the same character.

**Shape.** A 600 px card with a 16 px radius, a 1 px border and 32 px side padding (20 px on mobile). Buttons have a 12 px radius, matching the application's `rounded-xl`.

## 2.2 Components

| Component | Rule |
|---|---|
| Preview text | Hidden preheader drawn from `content_policy.preheader`, padded so the client does not pull body text into the preview |
| Living Line | A 4 px strand across the top of the card in the four contributor colours (parent, child, school, clinician). Built from table cells, with no image. It is the only decorative element |
| Logo | PNG at 150 px wide, with alt text "Threadline" styled as a serif wordmark, so the sender is clear with images off |
| Heading | One per email. Says what happened, in the recipient's terms |
| Greeting | "Hello {{display_name}}," only where the trigger supplies a name. Otherwise there is no greeting rather than "Hello there" |
| Primary message | One or two short paragraphs. The date is the only bolded content |
| Call to action | A single button with a padded-table construction and Outlook spacing hints, followed by the full link as text. No call to action where acting through a link would be unsafe (the security notice) or impossible (child invitation) |
| Secure-link panel | Present only on emails carrying a credential-like link: invitations, teacher link, password reset, verification. States the scope, single use where true, expiry and what to do if it has expired |
| Supporting note | Muted, 14 px. Privacy reassurance or context |
| Support | `support@threadline.com.au` as a mailto link where the recipient may need help |
| Safety line | Audience-specific, above the card's bottom edge |
| Footer | Why you received this; a reminder settings pointer for optional messages; "don't reply with health information"; support; "Every child, understood."; entity line |
| Evaluation banner | Shown only when the environment is not production. Amber band: "Private evaluation. This message comes from a synthetic Threadline Monitor evaluation environment. It contains no real patient information." Removing it changes nothing else in the design |

## 2.3 Writing rules

- Plain Australian English, written to the reader as "you". Contractions are welcome.
- Never include the child's name, a diagnosis, a score, findings, medication, observations or report content. Subjects and preview text follow the same rule.
- Never attach reports. Always send the reader to sign in.
- Never explain Threadline to someone who already uses it. Welcome and invitation emails get one sentence on what Monitor is for.
- Use the application's terms: questionnaire, review, review summary, care team, Monitor, Sign in, Settings.
- No em dashes, no exclamation marks, no promotional language, no "click here".
- Security notices never contain links. They tell the reader to sign in directly.

## 2.4 Audiences

| Audience | Tone | Safety line |
|---|---|---|
| Family | Warm, reassuring, practical | Not monitored continuously; 000 in danger; care team or GP for other worries |
| Clinician | Brief, professional | Not an emergency or continuously monitored service |
| Teacher | Respectful of their time, clear about scope and privacy | 000 in danger and school procedures |
| Child | Simple, kind, no pressure | 000 in danger; tell an adult you trust |
| Account (any role) | Neutral, security-minded | Not monitored continuously; 000 in danger |

## 2.5 Technical rules

Tables for layout, inline styles on every element, a `max-width` card wrapped in an MSO fixed-width table for Outlook, and a single small `<style>` block used only for mobile adjustments, which degrades safely where stripped. `color-scheme: light` is declared. No JavaScript, external fonts, background images, tracking pixels, web beacons or analytics parameters. Every link is a direct application URL. All variables are HTML-escaped by the existing interpolator.
