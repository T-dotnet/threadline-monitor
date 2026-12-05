import { Disclosure } from "../ui/disclosure";
import { Check, Pause, Play, Plus, Square, Target } from "lucide-react";
import { useMemo, useState, type FormEvent } from "react";
import { displayGoalProgress, effectiveGoalStatus, type GoalProgressDisplay } from "../domain/thread-chapters";
import type { PersonalisedGoal } from "../domain/model";
import { localCalendarDate } from "../domain/calendar-date";
import { Button } from "../ui/button";
import { Badge } from "../ui/badge";
import { EmptyState, Section, SectionContent, SectionHeader, SectionHeading } from "../ui/section";
import { RecordHeading, RecordMetadata, RecordText } from "../ui/record-timeline";
import { LabelValue, LabelValueList } from "../ui/label-value";
import { Input, Textarea, Radio } from "../ui/input";
import { FormActions, FormField } from "../ui/form";
import { useDemo } from "./use-demo";

export function GoalExperience({ patientId, compact = false, allowCreate = true, readOnly = false, onCreate, onUpdate, onStatus, onViewAll, appearance = "divider" }: { patientId: string; compact?: boolean; allowCreate?: boolean; readOnly?: boolean; onCreate?(): void; onUpdate?(goalId: string): void; onStatus?(goalId: string): void; onViewAll?(): void; appearance?: "card" | "divider" | "overview" }) {
  const demo = useDemo();
  const { state } = demo;
  const [creating, setCreating] = useState(false);
  const [expanded, setExpanded] = useState(!compact);
  const goals = state.personalisedGoals.filter((item) => item.patientId === patientId);
  const active = goals.filter((goal) => ["active", "paused"].includes(effectiveGoalStatus(state, goal)));
  const earlier = goals.filter((goal) => ["achieved", "closed"].includes(effectiveGoalStatus(state, goal)));
  const overview = appearance === "overview";
  const previewGoals = (overview ? goals.filter((goal) => effectiveGoalStatus(state, goal) === "active") : active).slice(0, 3);
  const divider = appearance === "divider" || overview;
  const goalAppearance = appearance === "card" ? "card" : "divider";
  const canCreate = allowCreate && (!readOnly || Boolean(onCreate));
  function beginGoal() { if (readOnly) onCreate?.(); else { setExpanded(true); setCreating(true); } }
  const emptyGoalAction = onViewAll ? <Button onClick={onViewAll}>Set a goal</Button> : canCreate ? <Button onClick={beginGoal}><Plus className="size-4" aria-hidden="true" />Set a goal</Button> : undefined;
  const emptyGoals = <EmptyState compact className="border-t-0 pt-0" icon={Target} title="No current goals are recorded." description={earlier.length ? "Earlier goals are kept below. Set a new goal when there is something else to work towards." : "Start with something that matters to the child and family. Keep each update alongside the goal."} action={emptyGoalAction} />;
  const createAction = canCreate && expanded && active.length > 0 ? <Button variant="ghost" onClick={() => readOnly ? onCreate?.() : setCreating((value) => !value)}><Plus className="h-4 w-4" />Set a goal</Button> : null;
  const Container = divider ? "section" : Section;
  return <Container className={divider ? "min-w-0 border-t border-divider pt-6" : compact ? "shadow-none" : undefined}>
    <SectionHeader variant={divider ? "embedded" : "section"}>{overview ? <><div className="flex flex-wrap items-center justify-between gap-x-3 gap-y-1"><SectionHeading>Goals updates</SectionHeading>{!expanded && goals.length ? <Button variant="ghost" className="-mr-3" aria-label={`View all goals and updates (${goals.length})`} onClick={() => onViewAll ? onViewAll() : setExpanded(true)}>All goals ({goals.length})</Button> : createAction}</div></> : <div className="flex items-center justify-between gap-3"><div><SectionHeading>Goals</SectionHeading><p className="mt-1 text-sm text-text-secondary">What matters, with every update kept in context.</p></div>{createAction}</div>}</SectionHeader>
    <SectionContent variant={divider ? "flush" : "section"}>
      {!expanded ? <>{previewGoals.length ? <ul className={overview ? "clinician-overview-observations clinician-overview-goals divide-y divide-divider" : "divide-y divide-divider"}>{previewGoals.map((goal) => { const latest = state.goalProgress.filter((item) => item.goalId === goal.id).sort((a, b) => b.observedOn.localeCompare(a.observedOn))[0]; const progress = latest ? displayGoalProgress(goal, latest, latest.sourceKind === "family_entry" ? "Family" : "Clinician") : null; return overview ? <OverviewGoalSummary key={goal.id} goal={goal} progress={progress} /> : <li key={goal.id} className="py-3 first:pt-0"><h3 className="font-semibold text-heading">{goal.title}</h3><p className="mt-1 text-sm text-text-secondary">{progress ? `${progress.primary} · ${formatDate(progress.observedOn)}` : "No updates yet."}</p>{progress?.note && progress.note !== progress.primary ? <p className="mt-1 text-sm text-text-secondary">{progress.note}</p> : null}</li>; })}</ul> : emptyGoals}{goals.length && !overview ? <Button className="mt-4" variant="ghost" onClick={() => onViewAll ? onViewAll() : setExpanded(true)}>{`View all goals and updates (${goals.length})`}</Button> : null}</> : <>
      {creating ? <GoalCreate patientId={patientId} onDone={() => setCreating(false)} /> : null}
      {active.length ? <div className="space-y-4">{active.map((goal) => <GoalCard key={goal.id} goal={goal} readOnly={readOnly} appearance={goalAppearance} onUpdate={() => onUpdate?.(goal.id)} onStatus={() => onStatus?.(goal.id)} />)}</div> : creating ? null : emptyGoals}
      {earlier.length ? <Disclosure className="mt-5 border-t border-divider pt-4"><summary>Earlier goals ({earlier.length})</summary><div className="mt-4 space-y-3">{earlier.map((goal) => <GoalCard key={goal.id} goal={goal} readOnly={readOnly} appearance={goalAppearance} onUpdate={() => onUpdate?.(goal.id)} onStatus={() => onStatus?.(goal.id)} />)}</div></Disclosure> : null}
      <p className="mt-4 text-xs text-text-secondary">Progress is descriptive. It does not prove that a treatment caused a change.</p>
      </>}
    </SectionContent>
  </Container>;
}

function OverviewGoalSummary({ goal, progress }: { goal: PersonalisedGoal; progress: GoalProgressDisplay | null }) {
  const numeric = ["numeric", "count", "frequency", "duration"].includes(goal.measurementType);
  return <li className="min-w-0">
    {progress ? <time dateTime={progress.observedOn} className="clinician-overview-record-date">{formatDate(progress.observedOn)}</time> : null}
    <RecordHeading>{goal.title}</RecordHeading>
    {progress ? <>
      {!numeric ? <RecordText className="mt-2 max-w-prose">{progress.primary}</RecordText> : null}
      {progress.note && progress.note !== progress.primary ? <RecordText className="mt-2 max-w-prose">{progress.note}</RecordText> : null}
    </> : <p className="mt-2 text-sm leading-6 text-text-secondary">No updates yet.</p>}
  </li>;
}

export function GoalCard({ goal, contentOnly = false, readOnly = false, onUpdate, onStatus, appearance = "divider" }: { goal: PersonalisedGoal; contentOnly?: boolean; readOnly?: boolean; onUpdate?(): void; onStatus?(): void; appearance?: "card" | "divider" }) {
  const demo = useDemo();
  const { state } = demo;
  const [showUpdate, setShowUpdate] = useState(false);
  const [busy, setBusy] = useState(false);
  const status = effectiveGoalStatus(state, goal);
  const updates = useMemo(() => state.goalProgress.filter((item) => item.goalId === goal.id).sort((a, b) => b.observedOn.localeCompare(a.observedOn)), [state.goalProgress, goal.id]);
  const visible = updates.slice(0, 2);
  async function transition(next: PersonalisedGoal["status"], reason: string) {
    setBusy(true);
    try { await demo.transitionGoalStatus(goal.id, next, reason); } finally { setBusy(false); }
  }
  const updateAction = <Button variant={contentOnly ? "brand" : "ghost"} onClick={() => readOnly ? onUpdate?.() : setShowUpdate((value) => !value)}>Update goal</Button>;
  return <article className={`${appearance === "divider" ? "border-b border-divider pb-5 last:border-0 last:pb-0" : "divider-row py-4"} ${status === "paused" ? "opacity-70" : ""}`}>
    <div className="flex flex-wrap items-start justify-between gap-data-column">
      <div className="min-w-0 flex-1 basis-64">
        {!contentOnly ? <><RecordHeading>{goal.title}</RecordHeading><Badge tone={status === "active" || status === "achieved" ? "success" : "neutral"} className="mt-field capitalize">{status}</Badge></> : null}
        <LabelValueList columns={1} className={contentOnly ? ( goal.description ? goal.targetDate ? "md:grid-cols-[minmax(0,3fr)_minmax(0,1fr)_minmax(0,1fr)]" : "md:grid-cols-[minmax(0,3fr)_minmax(0,1fr)]" : "md:grid-cols-2" ) : "mt-data-row"}>
          {goal.description ? <LabelValue label="Goal details"><span className="block max-w-prose">{goal.description}</span></LabelValue> : null}
          <LabelValue label="Goal source"><span className="block first-letter:uppercase">{goal.ownerType.replaceAll("_", " ")}</span></LabelValue>
          {goal.targetDate ? <LabelValue label="Target date">{formatDate(goal.targetDate)}</LabelValue> : null}
        </LabelValueList>
      </div>
      {!contentOnly || readOnly ? updateAction : null}
    </div>
    {contentOnly ? <h4 className="mt-section-compact text-base font-semibold leading-6 text-heading">Updates</h4> : null}
    {visible.length ? <ol className={contentOnly ? "mt-4 space-y-data-row" : "mt-4 space-y-3"}>{visible.map((progress) => { const item = displayGoalProgress(goal, progress, progress.sourceKind === "family_entry" ? "Family" : "Clinician"); return contentOnly ? <GoalUpdateRow key={progress.id} item={item} /> : <li key={progress.id} className="border-l border-divider pl-3"><RecordText variant={!contentOnly && ["numeric", "count", "frequency", "duration"].includes(goal.measurementType) ? "metric" : "body"}>{item.primary}</RecordText>{item.note && item.note !== item.primary ? <RecordText className="mt-field max-w-prose">{item.note}</RecordText> : null}<RecordMetadata className="mt-field"><time dateTime={item.observedOn}>{formatDate(item.observedOn)}</time><span aria-hidden="true">·</span><span>{item.author}</span></RecordMetadata></li>; })}</ol> : contentOnly ? <p className="mt-2 max-w-prose text-sm leading-6 text-text-secondary">No updates yet. Add a dated update when there is something to record about this goal.</p> : <EmptyState compact level={4} className="mt-3 border-t-0" icon={Target} title="No updates yet" description="Add a dated update when there is something to record about this goal." />}
    {updates.length > 2 ? <Disclosure className={contentOnly ? "goal-earlier-updates mt-6" : "mt-3"}><summary>{updates.length - 2} earlier updates</summary><ol className={contentOnly ? "mt-4 space-y-data-row" : "mt-3 space-y-3"}>{updates.slice(2).map((progress) => { const item = displayGoalProgress(goal, progress, progress.sourceKind === "family_entry" ? "Family" : "Clinician"); return contentOnly ? <GoalUpdateRow key={progress.id} item={item} /> : <li key={progress.id} className="text-sm"><RecordText variant={!contentOnly && ["numeric", "count", "frequency", "duration"].includes(goal.measurementType) ? "metric" : "body"}>{item.primary}</RecordText>{item.note && item.note !== item.primary ? <RecordText className="mt-field max-w-prose">{item.note}</RecordText> : null}<RecordMetadata className="mt-field"><time dateTime={item.observedOn}>{formatDate(item.observedOn)}</time><span aria-hidden="true">·</span><span>{item.author}</span></RecordMetadata></li>; })}</ol></Disclosure> : null}
    {showUpdate && !readOnly ? <GoalUpdate goal={goal} onDone={() => setShowUpdate(false)} /> : null}
    {readOnly ? <Button className="mt-4" variant="ghost" onClick={onStatus}>Change goal status</Button> : <section aria-label="Goal status" className={contentOnly ? `${updates.length > 2 ? "mt-0" : "mt-6"} border-t border-divider pt-4` : "mt-4 border-t border-divider pt-5"}><div className="flex flex-wrap items-center gap-2">{contentOnly ? updateAction : null}{status === "active" ? <><Button variant="ghost" disabled={busy} onClick={() => void transition("achieved", "Marked as achieved") }><Check className="h-4 w-4" />Mark as achieved</Button><Button variant="ghost" disabled={busy} onClick={() => void transition("paused", "Paused for now") }><Pause className="h-4 w-4" />Pause for now</Button><Button variant="ghost" disabled={busy} onClick={() => void transition("closed", "Stopped tracking") }><Square className="h-4 w-4" />Stop tracking</Button></> : <Button variant="ghost" disabled={busy} onClick={() => void transition("active", status === "paused" ? "Resumed" : "Restarted") }><Play className="h-4 w-4" />{status === "paused" ? "Resume" : "Restart"}</Button>}</div></section>}
  </article>;
}

function GoalUpdateRow({ item }: { item: GoalProgressDisplay }) {
  return <li data-ui="goal-update-row" className="grid min-w-0 gap-x-data-column gap-y-2 sm:grid-cols-[8rem_minmax(0,1fr)]">
    <div className="min-w-0 text-xs leading-[1.5] text-text-secondary sm:pt-1"><time dateTime={item.observedOn}>{formatDate(item.observedOn)}</time></div>
    <div className="min-w-0"><h4 className="text-sm font-normal leading-[1.5] text-heading">{item.primary}</h4><RecordMetadata className="mt-1.5"><Badge tone="info">{item.author}</Badge></RecordMetadata>{item.note && item.note !== item.primary ? <p className="mt-2 max-w-3xl whitespace-pre-line text-sm leading-relaxed text-text-secondary">{item.note}</p> : null}</div>
  </li>;
}

export function GoalCreate({ patientId, onDone, onBusyChange, embedded = false }: { patientId: string; onDone(): void; onBusyChange?(busy: boolean): void; embedded?: boolean }) {
  const demo = useDemo();
  const [type, setType] = useState<"qualitative" | "numeric" | "milestone">("qualitative");
  const [notice, setNotice] = useState("");
  const [busy, setBusy] = useState(false);
  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (busy) return;
    const form = event.currentTarget; const data = new FormData(form);
    setBusy(true); onBusyChange?.(true);
    try {
      await demo.createPersonalisedGoal({ patientId, title: String(data.get("title")), description: String(data.get("description")), measurementType: type, unit: type === "numeric" ? String(data.get("unit")) : "", targetDate: String(data.get("targetDate")) || null });
      form.reset(); onDone();
    } catch (error) { setNotice(`We could not confirm the save. Your entry is still here. ${error instanceof Error ? error.message : "Refresh the record before trying again."}`); }
    finally { setBusy(false); onBusyChange?.(false); }
  }
  return <form onSubmit={submit} className="flex flex-col gap-5"><fieldset disabled={busy} className="space-y-5">
    {!embedded ? <h3 className="font-semibold text-heading">Set a goal</h3> : null}
    <FormField label="Goal" required><Input name="title" required maxLength={160} /></FormField>
    <FormField label="What would make a difference?"><Textarea name="description" /></FormField>
    <fieldset><legend className="text-sm font-semibold text-heading">How would you like to keep track?</legend><div className="mt-2 grid gap-3 sm:grid-cols-3">{([['qualitative','In our own words'],['numeric','With a number'],['milestone','A milestone']] as const).map(([value,label]) => <label key={value} className="flex min-h-11 items-center gap-2 rounded-xl border border-field bg-surface p-3 text-sm"><Radio  name="type" checked={type === value} onChange={() => setType(value)} />{label}</label>)}</div></fieldset>
    {type === "numeric" ? <FormField label="What will you count or measure?" required><Input name="unit" required placeholder="For example, mornings" /></FormField> : null}
    <FormField label="Target date"><Input name="targetDate" type="date" /></FormField>
    <FormActions><Button type="submit" disabled={busy}>{busy ? "Saving..." : "Save goal"}</Button>{!embedded ? <Button variant="secondary" type="button" onClick={onDone}>Cancel</Button> : null}</FormActions>
    {notice ? <p role="alert" className="text-sm text-error">{notice}</p> : null}
  </fieldset></form>;
}

export function GoalUpdate({ goal, onDone, onBusyChange, embedded = false }: { goal: PersonalisedGoal; onDone(): void; onBusyChange?(busy: boolean): void; embedded?: boolean }) {
  const demo = useDemo();
  const numeric = ["numeric", "count", "frequency", "duration"].includes(goal.measurementType);
  const [notice, setNotice] = useState("");
  const [busy, setBusy] = useState(false);
  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault(); if (busy || !event.currentTarget.reportValidity()) return; const form = event.currentTarget; const data = new FormData(form); setBusy(true); onBusyChange?.(true);
    const note = String(data.get("note") ?? "").trim();
    const raw = String(data.get("value") ?? "");
    try {
      await demo.recordGoalProgress({ goalId: goal.id, observedOn: String(data.get("observedOn")), value: numeric ? { kind: "numeric", value: Number(raw) } : { kind: "qualitative", text: note }, note });
      form.reset(); onDone();
    } catch (error) { setNotice(`We could not confirm the save. Your entry is still here. ${error instanceof Error ? error.message : "Try refreshing the record before submitting again."}`); } finally { setBusy(false); onBusyChange?.(false); }
  }
  return <form onSubmit={submit}><fieldset disabled={busy} className="space-y-5">
    <FormField label="Observation date" required><Input name="observedOn" type="date" defaultValue={localCalendarDate()} required /></FormField>
    {numeric ? <FormField label={`Value${goal.unit ? ` (${goal.unit})` : ""}`} required><Input name="value" type="number" inputMode="decimal" step="any" required /></FormField> : null}
    <FormField label={numeric ? "Note" : "What changed?"} required={!numeric}><Textarea name="note" required={!numeric} /></FormField>
    <FormActions><Button type="submit" disabled={busy}>{busy ? "Saving..." : "Save update"}</Button>{!embedded ? <Button type="button" variant="secondary" onClick={onDone}>Cancel</Button> : null}</FormActions>
    {notice ? <p role="alert" className="text-sm text-error">{notice}</p> : null}
  </fieldset></form>;
}

function formatDate(value: string) { return new Date(`${value.slice(0, 10)}T00:00:00`).toLocaleDateString("en-AU", { day: "numeric", month: "short", year: "numeric" }); }
