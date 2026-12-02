# Threadline components and divider layouts

The application and Storybook import the same components from `src/ui` and the same tokens from `src/ui/theme.css`. Storybook runs locally at `http://127.0.0.1:6007/`.

```sh
npm run storybook
npm run build-storybook
npm run storybook:preview
npm run check:storybook
npm run check:ui
```

`build-storybook` produces a self-contained catalogue in `storybook-static/`. `storybook:preview` serves that build at `http://127.0.0.1:6008/` without the development compiler. `check:ui` scans every application module and verifies that every exported master UI component has a story. Use `node scripts/check-ui-consistency.mjs --json` for the file inventory and component usage.

## Master components

| Purpose | Components |
| --- | --- |
| Page introduction | PageContainer, PageHeader |
| Content sections | Section, SectionHeading, SectionHeader, SectionContent, Divider, EmptyState |
| Repeated content | DividerList, RecordTimeline, RecordTimelineEntry, RecordHeading, RecordMetadata, RecordText |
| Labelled data | LabelValue |
| Progressive disclosure | Disclosure, DisclosureRow, InlineDisclosure, DisclosureTrigger |
| Actions | Button, ButtonLink, ActionMenu |
| Fields | Input, Select, Textarea, Checkbox, Radio, FormField, FormIntro, FormActions |
| Filtering | RecordListControls, RecordSearchField, RecordFilterField |
| Feedback | Badge, FeedbackNotice, SaveFeedback, EvidenceInfo |
| Secondary navigation | SectionNavigation, SideMenuLayout |
| Protected editing | Modal |
| Brand | ThreadlineLogo, ThreadLine, ThreadMark |

Use divider sections for page content. Boundaries share `border-divider`; headings use the shared page and section hierarchy. Lists separate siblings with horizontal rules. Keep source, date, informant and status attached to their record. The old Card exports remain compatibility aliases for Section; application pages import Section directly.

Controls retain visible field boundaries. Dialogs, dropdown menus, selectable answers and semantic status notices retain the surface treatments needed for their function. Email and SMS previews preserve the message format being previewed. These are intentional exceptions to the unboxed page-content pattern.

Use LabelValue for read-only label-and-data pairs inside a definition list. Labels use regular 12px secondary text; values use the shared RecordText component: regular 14px heading-colour text with a 24px line height, matching Overview observation notes. The component owns this typography and the 4px label-to-value gap. Goal updates, their recorded dates and accompanying notes share it, with 24px between columns and 16px between rows. Layout belongs to the parent.

## Catalogue coverage

The catalogue includes clinician Home and Clients; Overview, Story, each Care topic, Care setup, recording checklist, monitoring settings, Evidence results, questionnaires, history, Reviews and review preparation; all Sharing destinations; family Home, Story, Evidence and Sharing; Settings; each administration area; sign-in, recovery, account states, legal documents and an unavailable external collection link. Care-entry forms have separate pattern stories.

The structural scan also covers the retained legacy views. Page stories mount the actual application router where a route exists, and use the actual exported page component for administration and public surfaces. They do not make live integration or clinical claims.

## Fixture isolation

The Storybook-only Vite configuration substitutes `.storybook/demo.tsx` for the authenticated data hook and `.storybook/supabase.ts` for the backend client. It uses existing synthetic fixtures, disables remote authentication and delivery, and rejects writes. The normal application build keeps its real provider. Component examples may change their own local UI state.

When adding a master component, add a story that imports it directly. When adding a page, add a page story and run the structural check, type check, production builds, application tests and desktop/mobile rendering checks. The scan rejects legacy Card imports, native select/textarea duplicates, enclosed content panels and inconsistent divider colours.

## Clinician consolidation contract

Home, Clients, client records, family views, Settings, Evidence Library and guided reviews use one PageContainer with an 80rem maximum outer width. The page and app top bar share --page-max-width and --page-gutter: 16px below 768px and 32px from 768px. Administration header, navigation and content wrappers use the same page-container class. Keep reading measures on text and inner form columns, with no page-level width overrides. Standalone public authentication and legal surfaces retain their focused layouts. Settings and the clinician Sharing tab use the same SideMenuLayout template, with a persistent grouped side menu, active destination, reading-width content column and one labelled mobile selector. Both use PageHeader for destination titles; Sharing uses a level-two heading beneath the client identity. Settings destinations are Profile, Notifications, Practice (clinicians), Connected products (families), Privacy and security, Help and support, Evidence Library and Legal and policies. Every destination has its own URL. Account forms retain unfinished input when switching settings sections. All share responsive gutters, page headers and 24px section headings.

Care categories filter the same dated record list, keeping search and counts visible. Record titles lead each entry in Inter 600 at 16px. Category follows as a compact 12px informational Badge; informant and context remain regular 12px secondary text. Review entries use their actual status label and semantic tone in this same position, without repeating the generic record type or duplicating the status beside the title. Informational category labels describe the kind of record without implying a clinical outcome or warning. Narrative uses 14px primary text with a 65ch measure, followed by a compact 12px source and record-reference footer. Source attribution stays inline. Additional request, response and review detail remains available on request.

Care, Story, measurement history, questionnaire requests, Reviews and shared history use RecordTimelineEntry. Overview summaries and latest measurement results use the same RecordHeading and RecordMetadata components. Storybook imports the same masters, so changes to these roles reach each destination without page-specific copies. Editing uses protected dialogs, including goals reached from Overview. Monitoring, diary and participation detail remains available on request.

SectionNavigation uses links for destinations, roving tabs with panel relationships for local views, and aria-current steps with a compact mobile selector for guided reviews. Empty states explain what is absent and provide the relevant next action. The shared EmptyState uses a contextual icon, a clear title, concise guidance and a prominent next action. Use its compact treatment within existing sections. First-use views offer an available creation or import action; filtered views offer a clear-filters action; read-only views explain how information becomes available. Keep category navigation available when a record is empty, and omit search and zero counts until there is content to browse. FeedbackNotice distinguishes errors from successful saves; unconfirmed saves preserve input and do not offer a duplicate-write shortcut. Settings reference destinations participate in browser history.

## Sharing component contract

Sharing uses the structured SectionHeader heading, description, icon and actions slots, RecordHeading, RecordMetadata and RecordText, and LabelValue for definition lists. DividerList owns the separators between sibling records and disclosures. Resource links use ButtonLink, which shares typography, spacing and variants with Button while retaining native link behavior.

Messages exposes New message in its section header and uses the protected Modal and form components. Family Sharing has a visible page title, client context and one return action. The clinician catalogue includes empty and populated Sharing states; these fixtures remain synthetic and saving and external delivery stay disabled.
