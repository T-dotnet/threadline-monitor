import { useRevealSavedRecord } from "./saved-record-reveal";
import { RecordDisclosureSummary } from "../ui/record-grouping";
import { useState } from "react";
import { Search, Target } from "lucide-react";
import { effectiveGoalStatus } from "../domain/thread-chapters";
import type { PersonalisedGoal } from "../domain/model";
import { Badge } from "../ui/badge";
import { Button } from "../ui/button";
import { Disclosure } from "../ui/disclosure";
import { Modal } from "../ui/modal";
import { EmptyState, SectionHeading } from "../ui/section";
import { RecordFilterField, RecordListControls, RecordSearchField, RecordResultsStatus } from "../ui/record-list-controls";
import { GoalCard, GoalCreate } from "./GoalExperience";
import { useDemo } from "./use-demo";

const labels: Record<PersonalisedGoal["status"], string> = { active: "In progress", paused: "Paused", achieved: "Achieved", closed: "Closed" };
const order = { active: 0, paused: 1, achieved: 2, closed: 3 };
export function GoalsWorkspace({ patientId, focusGoalId }: { patientId: string; focusGoalId?: string }) {
  const { state } = useDemo();
  useRevealSavedRecord(focusGoalId, "data-goal-id");
  const [query, setQuery] = useState("");
  const [status, setStatus] = useState("all");
  const [creating, setCreating] = useState(false);
  const [busy, setBusy] = useState(false);
  const goals = state.personalisedGoals.filter((goal) => goal.patientId === patientId);
  const updatedGoalIds = new Set(state.goalProgress.filter((update) => update.patientId === patientId).map((update) => update.goalId));
  const term = query.trim().toLocaleLowerCase();
  const filtered = status !== "all" || Boolean(term);
  const filterDescription = [status !== "all" ? `Goal status: ${labels[status as PersonalisedGoal["status"]]}` : "", term ? `Search: “${query.trim()}”` : ""].filter(Boolean).join(" · ");
  function clearFilters() { setQuery(""); setStatus("all"); }
  const matching = goals.filter((goal) => (status === "all" || effectiveGoalStatus(state, goal) === status) && (!term || [goal.title, goal.description, ...state.goalProgress.filter((update) => update.goalId === goal.id).map((update) => update.note)].join(" ").toLocaleLowerCase().includes(term)))
    .sort((a, b) => order[effectiveGoalStatus(state, a)] - order[effectiveGoalStatus(state, b)] || a.title.localeCompare(b.title));
  return <section aria-label="Goals" className="min-w-0">
    <header className="flex flex-wrap items-center justify-between gap-3"><div><SectionHeading>Goals</SectionHeading><p className="mt-2 text-sm text-text-secondary">What matters, with every update kept alongside the goal.</p></div></header>
    <RecordListControls contextual showFilterSummary={false} filterTitle="Filter goals" label="Goal filters"><RecordFilterField label="Goal status" value={status} onChange={setStatus} options={[{ value: "all", label: "All statuses" }, ...Object.entries(labels).map(([value, label]) => ({ value, label }))]} /><RecordSearchField label="Search goals" placeholder="Search goals, details or updates" value={query} onChange={setQuery} /></RecordListControls>
    <RecordResultsStatus actions={filtered ? <Button variant="ghost" onClick={clearFilters}>Clear filters</Button> : undefined}>Showing {matching.length} of {goals.length} {goals.length === 1 ? "goal" : "goals"} · {filterDescription || "In progress first"}</RecordResultsStatus>
    {matching.length ? <div>{matching.map((goal) => { const current = effectiveGoalStatus(state, goal); return <Disclosure key={goal.id} className="last:border-b" data-goal-id={goal.id}><RecordDisclosureSummary label={goal.title} badges={<>{updatedGoalIds.has(goal.id) ? <Badge tone="warning">Updated</Badge> : null}<Badge className={current === "paused" || current === "closed" ? "bg-text-disabled/20" : undefined} tone={current === "active" ? "info" : current === "achieved" ? "success" : "neutral"}>{labels[current]}</Badge></>} /><div className="pt-5"><GoalCard goal={goal} contentOnly /></div></Disclosure>; })}</div> : <EmptyState icon={goals.length ? Search : Target} title={goals.length ? "No matching goals" : "No goals recorded yet"} description={goals.length ? "Try another search or status." : "Set a goal that matters to the child and family. Updates will stay alongside it."} action={goals.length ? undefined : <Button onClick={() => setCreating(true)}>Set a goal</Button>} />}
    {creating ? <Modal title="Set a goal" busy={busy} onClose={() => setCreating(false)}><GoalCreate patientId={patientId} embedded onBusyChange={setBusy} onDone={() => setCreating(false)} /></Modal> : null}
  </section>;
}
