import { useState } from "react";
import { Search, Target } from "lucide-react";
import { effectiveGoalStatus } from "../domain/thread-chapters";
import type { PersonalisedGoal } from "../domain/model";
import { Badge } from "../ui/badge";
import { Button } from "../ui/button";
import { Disclosure } from "../ui/disclosure";
import { Modal } from "../ui/modal";
import { EmptyState, SectionHeading } from "../ui/section";
import { RecordFilterField, RecordListControls, RecordSearchField } from "../ui/record-list-controls";
import { GoalCard, GoalCreate } from "./GoalExperience";
import { useDemo } from "./use-demo";

const labels: Record<PersonalisedGoal["status"], string> = { active: "In progress", paused: "Paused", achieved: "Achieved", closed: "Closed" };
const order = { active: 0, paused: 1, achieved: 2, closed: 3 };
export function GoalsWorkspace({ patientId }: { patientId: string }) {
  const { state } = useDemo();
  const [query, setQuery] = useState("");
  const [status, setStatus] = useState("all");
  const [creating, setCreating] = useState(false);
  const [busy, setBusy] = useState(false);
  const goals = state.personalisedGoals.filter((goal) => goal.patientId === patientId);
  const updatedGoalIds = new Set(state.goalProgress.filter((update) => update.patientId === patientId).map((update) => update.goalId));
  const term = query.trim().toLocaleLowerCase();
  const matching = goals.filter((goal) => (status === "all" || effectiveGoalStatus(state, goal) === status) && (!term || [goal.title, goal.description, ...state.goalProgress.filter((update) => update.goalId === goal.id).map((update) => update.note)].join(" ").toLocaleLowerCase().includes(term)))
    .sort((a, b) => order[effectiveGoalStatus(state, a)] - order[effectiveGoalStatus(state, b)] || a.title.localeCompare(b.title));
  return <section aria-label="Goals" className="min-w-0">
    <header className="flex flex-wrap items-center justify-between gap-3"><div><SectionHeading>Goals</SectionHeading><p className="mt-1 text-sm text-text-secondary">What matters, with every update kept alongside the goal.</p></div></header>
    <RecordListControls label="Goal filters"><RecordFilterField label="Goal status" value={status} onChange={setStatus} options={[{ value: "all", label: "All statuses" }, ...Object.entries(labels).map(([value, label]) => ({ value, label }))]} /><RecordSearchField label="Search goals" placeholder="Search goals, details or updates" value={query} onChange={setQuery} /></RecordListControls>
    <p role="status" className="py-4 text-sm text-text-secondary">{matching.length} {matching.length === 1 ? "goal" : "goals"}{status !== "all" || term ? ` of ${goals.length}` : ""} · In progress first</p>
    {matching.length ? <div>{matching.map((goal) => { const current = effectiveGoalStatus(state, goal); return <Disclosure key={goal.id} className="last:border-b" data-goal-id={goal.id}><summary><span className="flex min-w-0 flex-1 flex-wrap items-center justify-between gap-3 pr-3"><span className="min-w-0 break-words">{goal.title}</span><span className="ml-auto flex min-w-0 flex-wrap items-center gap-2">{updatedGoalIds.has(goal.id) ? <Badge tone="warning">Updated</Badge> : null}<Badge className={current === "paused" || current === "closed" ? "bg-text-disabled/20" : undefined} tone={current === "active" ? "info" : current === "achieved" ? "success" : "neutral"}>{labels[current]}</Badge></span></span></summary><div className="pt-5"><h3 className="mb-3 font-semibold text-heading">Goal details</h3><GoalCard goal={goal} contentOnly /></div></Disclosure>; })}</div> : <EmptyState icon={goals.length ? Search : Target} title={goals.length ? "No matching goals" : "No goals recorded yet"} description={goals.length ? "Try another search or status." : "Set a goal that matters to the child and family. Updates will stay alongside it."} action={goals.length ? <Button variant="secondary" onClick={() => { setQuery(""); setStatus("all"); }}>Clear filters</Button> : <Button onClick={() => setCreating(true)}>Set a goal</Button>} />}
    {creating ? <Modal title="Set a goal" busy={busy} onClose={() => setCreating(false)}><GoalCreate patientId={patientId} embedded onBusyChange={setBusy} onDone={() => setCreating(false)} /></Modal> : null}
  </section>;
}
