# Threadline modal template

Use `src/ui/modal.tsx` for every dialog. The reference is the product owner's Record intervention screenshot supplied on 2 December 2026. Keep the existing Threadline type, colour and control tokens.

## Structure

1. A sentence-case action title in Fraunces.
2. Client context beneath the title, where the dialog concerns a client. Put a questionnaire or other relevant object in `description` when needed.
3. A divided header and a separately scrolling body.
4. Short instructions, followed by fields in reading order. Use a single column by default. Pair short related values, such as height and weight, only where that improves scanning.
5. Actions after the fields and necessary context. Put the primary action first, followed by alternatives. Use the danger variant for a destructive action.
6. Keep the dialog open after a confirmed save until the person selects Done, unless the existing workflow deliberately returns to its parent dialog.

The standard desktop width is 48rem, with 28px horizontal padding and a 16px corner radius. Mobile uses the available viewport, 20px horizontal padding and vertically stacked actions. Headers and close controls stay available while the body scrolls.

## Shared components

- `Modal`: title, client `context`, optional `description`, focus trapping, background inertness, scroll locking, dismissal, navigation protection and focus return.
- `FormField`: a visible label connected to one control, plus a Required or Optional marker. Pass `required` to both the field and the native control when the value is required. Markers do not become part of the control's accessible name.
- `FormIntro`: short instructions in the standard secondary text style.
- `FormActions`: consistent primary-first action placement and responsive stacking.
- `Input`: the shared input control. Native selects and textareas receive the same control styling inside `FormField`.

```tsx
<Modal
  title="Record intervention"
  context={patient.givenName}
  busy={busy}
  resetKey={acknowledgedSave}
  onClose={close}
>
  <form onSubmit={save} className="space-y-5">
    <FormIntro />
    <fieldset disabled={busy} className="space-y-5">
      <FormField label="Title" required>
        <Input name="title" required />
      </FormField>
      <FormField label="Detail">
        <textarea name="detail" />
      </FormField>
      <FormActions>
        <Button type="submit">{busy ? "Saving..." : "Save record"}</Button>
      </FormActions>
    </fieldset>
  </form>
</Modal>
```

## Behaviour contracts

Keep API payloads, governed choices, response states and factual boundary text in the owning form. A presentation change must not invent clinical defaults or change validation rules.

Disable editing and dismissal while a write is pending. Announce errors without clearing the entry or claiming that an unconfirmed write never happened. Reset dirty state only after an acknowledged save or explicit reset. Changed entries require explicit discard, including navigation. Preserve the focused control when returning from discard confirmation. Return focus to the initiating control when the dialog closes.

Use `initialFocusSelector` only when an existing workflow needs a particular field first, such as the observation narrative. Read-only dialogs and explicit confirmations can pass `dirty={false}`. Do not add another overlay, custom dialog markup or independent focus-trap implementation.

## Migrated surfaces

The shared shell covers care setup and all care entries, goals and goal updates, observations, measure requests, teacher and youth invitations, schedule and request activity, and product disconnection. Changes to the template apply to these surfaces together.
