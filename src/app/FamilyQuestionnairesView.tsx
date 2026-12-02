import { ArrowLeft, CheckCircle2, ChevronRight } from "lucide-react";
import { displayDate } from "../domain/longitudinal";
import { familyVisibleRequests } from "../domain/story";
import { Badge } from "../ui/badge";
import { Button } from "../ui/button";
import { Disclosure } from "../ui/disclosure";
import { EmptyState, PageHeader } from "../ui/section";
import { RecordHeading, RecordMetadata } from "../ui/record-timeline";
import { EvidenceInfo } from "../ui/evidence-info";
import { MeasurementPanel } from "./MeasurementPanel";
import { useDemo } from "./use-demo";

export function FamilyQuestionnairesView({ patientId, requestId, onOpenRequest, onShowAll }: { patientId: string; requestId?: string; onOpenRequest(requestId: string): void; onShowAll(): void }) {
  const { state, user } = useDemo();
  const ownDraft = (id: string) => state.measurementSessions.find((item) => item.patientId === patientId && item.requestId === id && item.contributorId === user?.id && ["draft", "in_progress"].includes(item.status));
  const requests = familyVisibleRequests(state.measurementRequests, patientId).sort((a, b) => Number(Boolean(ownDraft(b.id))) - Number(Boolean(ownDraft(a.id))) || (a.dueDate ?? "9999").localeCompare(b.dueDate ?? "9999") || a.id.localeCompare(b.id));
  const previous = state.measurementRequests.filter((item) => item.patientId === patientId && item.respondent === "parent" && ["completed", "cancelled", "expired"].includes(item.status)).sort((a, b) => String(b.completedAt ?? b.issuedAt).localeCompare(String(a.completedAt ?? a.issuedAt)));
  if (requestId) return <section aria-label="Your questionnaire">
    <Button className="-ml-3 mb-5" variant="ghost" onClick={onShowAll}><ArrowLeft className="size-4" aria-hidden="true" />All questionnaires</Button>
    <MeasurementPanel key={requestId} patientId={patientId} requestId={requestId} sections="requests" autoStart onCloseQuestionnaire={onShowAll} />
  </section>;

  return <section aria-label="Family questionnaires" className="max-w-4xl">
    <PageHeader level={2} title="Your questionnaires" description={requests.length ? `${requests.length} ${requests.length === 1 ? "questionnaire" : "questionnaires"} to complete. You can save your answers and come back.` : "Questionnaires shared with you will appear here."} />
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
    <Disclosure className="mt-8"><summary className="text-sm font-semibold text-link">Previous questionnaires and results</summary><div className="mt-5 space-y-6">
      {previous.length ? <ul aria-label="Previous questionnaires" className="divide-y divide-divider">{previous.map((request) => <li key={request.id} className="py-4"><RecordHeading>{request.displayName}</RecordHeading><RecordMetadata className="mt-2"><Badge tone="neutral" className="capitalize">{request.status}</Badge>{request.completedAt ? <time dateTime={request.completedAt}>Completed {displayDate(request.completedAt)}</time> : null}</RecordMetadata></li>)}</ul> : null}
      <MeasurementPanel patientId={patientId} sections="history" />
    </div></Disclosure>
    <Disclosure><summary className="text-sm font-semibold text-link">About these questionnaires</summary><div className="mt-4 max-w-prose space-y-4 text-sm leading-6 text-text-secondary"><p>Your answers are kept with the questionnaire they belong to, separately from other people's contributions.</p>{requests.some((item) => item.instrumentKey === "swan") ? <p>SWAN remains an interim instrument with its own identity and scoring. It is not SNAP-5 and the two are never combined.</p> : null}<EvidenceInfo label="Why these measures matter" explanationKeys={["uc-04-adhd-symptom-scores", "uc-05-parent-and-teacher-comparisons", "uc-06-functional-impairment-scores", "uc-07-emotional-wellbeing-scores", "uc-14-clinical-global-impression"]} /></div></Disclosure>
  </section>;
}
