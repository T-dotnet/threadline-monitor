import { useId, useState } from "react";
import { ArrowLeft, CheckCircle2, ChevronRight } from "lucide-react";
import { displayDate } from "../domain/longitudinal";
import { roleName } from "../domain/presentation";
import type { MeasurementRequest } from "../domain/model";
import { familyVisibleRequests } from "../domain/story";
import { Badge } from "../ui/badge";
import { Button } from "../ui/button";
import { Disclosure } from "../ui/disclosure";
import { EmptyState, PageHeader } from "../ui/section";
import { RecordHeading, RecordMetadata } from "../ui/record-timeline";
import { EvidenceInfo } from "../ui/evidence-info";
import { MeasurementPanel } from "./MeasurementPanel";
import { OtherQuestionnaireRequests } from "./OtherQuestionnaireRequests";
import { CheckInEffortDetails } from "./CheckInEffortDetails";
import { ConsolidatedMeasurementTrajectories } from "./ConsolidatedMeasurements";
import { SectionNavigation } from "../ui/section-navigation";
import { requestStatusLabel } from "../domain/collection";
import { useDemo } from "./use-demo";

const requestKindLabels: Record<MeasurementRequest["requestKind"], string> = { plan: "Scheduled", ad_hoc: "One-off", review: "Review", family_initiated: "Family initiated" };

export function FamilyQuestionnairesView({ patientId, requestId, section, onSectionChange, onOpenRequest, onShowAll }: { patientId: string; requestId?: string; section?: "requests" | "history"; onSectionChange?(section: "requests" | "history"): void; onOpenRequest(requestId: string): void; onShowAll(): void }) {
  const { state, user } = useDemo();
  const [localView, setLocalView] = useState<"requests" | "history">("requests");
  const view = section ?? localView;
  const navigationId = useId();
  function selectView(next: "requests" | "history") { setLocalView(next); onSectionChange?.(next); }
  const previousRequests = state.measurementRequests.filter((item) => item.patientId === patientId && item.respondent !== "teacher" && ["completed", "cancelled", "expired"].includes(item.status))
    .sort((left, right) => (right.completedAt ?? right.dueDate ?? "").localeCompare(left.completedAt ?? left.dueDate ?? "") || left.id.localeCompare(right.id));
  const ownDraft = (id: string) => state.measurementSessions.find((item) => item.patientId === patientId && item.requestId === id && item.contributorId === user?.id && ["draft", "in_progress"].includes(item.status));
  const requests = familyVisibleRequests(state.measurementRequests, patientId).sort((a, b) => Number(Boolean(ownDraft(b.id))) - Number(Boolean(ownDraft(a.id))) || (a.dueDate ?? "9999").localeCompare(b.dueDate ?? "9999") || a.id.localeCompare(b.id));
  const otherRequests = state.measurementRequests.filter((item) => item.patientId === patientId && (item.respondent === "child" || item.respondent === "clinician") && ["issued", "pending", "in_progress", "overdue"].includes(item.status))
    .sort((a, b) => (a.dueDate ?? "9999").localeCompare(b.dueDate ?? "9999") || a.id.localeCompare(b.id));
  if (requestId) return <section aria-label="Your questionnaire">
    <Button className="-ml-3 mb-5" variant="ghost" onClick={onShowAll}><ArrowLeft className="size-4" aria-hidden="true" />All questionnaires</Button>
    <MeasurementPanel key={requestId} patientId={patientId} requestId={requestId} sections="requests" autoStart onCloseQuestionnaire={onShowAll} />
  </section>;

  return <section aria-label="Family questionnaires" className="max-w-4xl">
    <PageHeader level={2} title="Your questionnaires" description={view === "history" ? "Previous questionnaires, results and recorded answers, with their original dates and sources." : requests.length ? `${requests.length} ${requests.length === 1 ? "questionnaire" : "questionnaires"} to complete. You can save your answers and come back.` : "Questionnaires shared with you will appear here."} />
    <SectionNavigation<"requests" | "history"> id={navigationId} label="Questionnaire views" mode="tabs" value={view} onChange={selectView} panelId={`${navigationId}-panel`} items={[{ value: "requests", label: "To complete" }, { value: "history", label: "Previous results" }]} />
    <div id={`${navigationId}-panel`} role="tabpanel" aria-labelledby={`${navigationId}-${view}`} className="mt-6">
      {view === "history" ? <div className="space-y-8">
        <p className="max-w-prose text-sm leading-6 text-text-secondary">Read previous results and the answers recorded with them. Each person's contribution keeps its own date and source.</p>
        {previousRequests.length ? <section aria-label="Previous questionnaires">
          <h3 className="font-serif text-2xl text-heading">Previous questionnaires</h3>
          <ul className="mt-4 divide-y divide-divider border-y border-divider">{previousRequests.map((request) => <li key={request.id} className="flex flex-wrap items-start justify-between gap-3 py-5">
            <div className="min-w-0">
              <RecordHeading level={4}>{request.displayName}</RecordHeading>
              <RecordMetadata className="mt-2">{request.completedAt ? <><time dateTime={request.completedAt}>Completed {displayDate(request.completedAt)}</time><span aria-hidden="true">·</span></> : null}{request.dueDate ? <time dateTime={request.dueDate}>Requested for {displayDate(request.dueDate)}</time> : <span>{request.dueLabel || "No due date recorded"}</span>}</RecordMetadata>
              <RecordMetadata className="mt-2"><span>{roleName(request.respondent)}</span><span aria-hidden="true">·</span><span>Instrument version {request.instrumentVersion}</span><span aria-hidden="true">·</span><span>{requestKindLabels[request.requestKind]} request</span></RecordMetadata>
            </div>
            <Badge tone={request.status === "completed" ? "success" : "neutral"}>{requestStatusLabel(request.status)}</Badge>
          </li>)}</ul>
        </section> : null}
        <ConsolidatedMeasurementTrajectories patientId={patientId} />
        <MeasurementPanel patientId={patientId} showPlan={false} sections="history" />
      </div> : <>
    <CheckInEffortDetails patientId={patientId} showSummary />
    {requests.length ? <ul aria-label="Questionnaires to complete" className="divide-y divide-divider border-y border-divider">{requests.map((request, index) => {
      const draft = ownDraft(request.id);
      return <li key={request.id} className="grid min-w-0 items-start gap-4 py-6 sm:grid-cols-[minmax(0,1fr)_auto] sm:gap-6">
        <div className="min-w-0"><RecordHeading>{request.displayName}</RecordHeading>
          <RecordMetadata className="mt-2">{request.dueDate ? <time dateTime={request.dueDate}>Due {displayDate(request.dueDate)}</time> : <span>{request.dueLabel || "No due date recorded"}</span>}<span aria-hidden="true">·</span><Badge tone={draft ? "info" : request.status === "overdue" ? "warning" : "neutral"}>{draft ? "In progress" : request.status === "overdue" ? "Overdue" : "Not started"}</Badge></RecordMetadata>
          {draft ? <p className="mt-3 text-sm leading-6 text-text-secondary">{draft.responses.length ? `${draft.responses.length} ${draft.responses.length === 1 ? "response" : "responses"} saved. Continue where you left off.` : "Your questionnaire is ready to continue."}</p> : null}
        </div>
        <Button variant={index === 0 ? "brand" : "secondary"} className="justify-self-start sm:min-w-28 sm:justify-self-end" aria-label={`${draft ? "Continue" : "Start"} ${request.displayName}`} onClick={() => onOpenRequest(request.id)}>{draft ? "Continue" : "Start"}<ChevronRight className="size-4" aria-hidden="true" /></Button>
      </li>;
    })}</ul> : <EmptyState icon={CheckCircle2} title="You're up to date" description="You have no questionnaires to complete. New requests from your care team will appear here." />}
        <OtherQuestionnaireRequests requests={otherRequests} />
      </>}
    </div>
    <Disclosure className="mt-8"><summary>About these questionnaires</summary><div className="mt-4 max-w-prose space-y-4 text-sm leading-6 text-text-secondary"><p>Your answers are kept with the questionnaire they belong to, separately from other people's contributions.</p>{requests.some((item) => item.instrumentKey === "swan") ? <p>SWAN remains an interim instrument with its own identity and scoring. It is not SNAP-5 and the two are never combined.</p> : null}<EvidenceInfo label="Why these measures matter" explanationKeys={["uc-04-adhd-symptom-scores", "uc-05-parent-and-teacher-comparisons", "uc-06-functional-impairment-scores", "uc-07-emotional-wellbeing-scores", "uc-14-clinical-global-impression"]} /></div></Disclosure>
  </section>;
}
