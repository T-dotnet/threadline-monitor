import { snapshotRecordSave, savedRecordTarget, useRevealSavedRecord, type SavedRecordTarget, type RecordSaveSnapshot } from "./saved-record-reveal";
import { ClinicianMessages } from "./ClinicianMessages";
import { ConnectedProductsPanel } from "./ConnectedProductsPanel";
import { LabelValue, LabelValueList } from "../ui/label-value";
import { Disclosure } from "../ui/disclosure";
import { DividerList, EmptyState, PageContainer, PageHeader, SectionHeading } from "../ui/section";
import { SectionNavigation } from "../ui/section-navigation";
import { ArrowLeft, CalendarDays, ChevronDown, ChevronRight, MessageSquareText, SlidersHorizontal } from "lucide-react";
import { useEffect, useId, useRef, useState, type ReactNode } from "react";
import { sentenceLabel } from "../domain/story";
import { authoritativeNextReviewDate, clinicianPrimaryAction, duePhysicalChecks } from "../domain/thread-chapters";
import { displayDate } from "../domain/longitudinal";
import { pendingCareSetupItems } from "../domain/care-setup";
import { Button } from "../ui/button";
import { Badge } from "../ui/badge";
import { RecordMetadata, RecordText } from "../ui/record-timeline";
import { ThreadLine } from "../ui/thread-line";
import { ClinicalReviewWorkflow } from "./ClinicalReviewWorkflow";
import { ReviewsPanel } from "./ReviewsPanel";
import { ConsentControls } from "./ConsentControls";
import { GoalsWorkspace } from "./GoalsWorkspace";
import { GoalExperience } from "./GoalExperience";
import { OverviewLatest } from "./OverviewLatest";
import { CareSetupNotice } from "./CareSetupNotice";
import { OverviewCareSetup } from "./OverviewCareSetup";
import { CareWorkspace, type CareEntry } from "./CareWorkspace";
import { PatientEvidencePanel } from "./PatientEvidencePanel";
import { RequestMeasureAction } from "./RequestMeasureAction";
import { type RecordKind, RecordSheet } from "./RecordSheet";
import { EarlierChapters, CurrentStoryChapter } from "./StoryRecord";
import { ActionMenu } from "../ui/action-menu";
import { homeLocation, locationHref, type CareSection, type RecordSection, type WorkspaceLocation } from "./app-navigation";
import { threadContributions, threadSummary } from "../domain/thread-experience";
import { useDemo } from "./use-demo";
import { RecordActivityBadges, useClinicianRecordActivity } from "./record-activity";

type Panel = RecordSection;
const tabs: { key: Panel; label: string }[] = [
  { key: "overview", label: "Overview" }, { key: "goals", label: "Goals" }, { key: "story", label: "Story" },
  { key: "care", label: "Care" }, { key: "evidence", label: "Evidence" }, { key: "reports", label: "Reviews" },
  { key: "messages", label: "Messages" }, { key: "sharing", label: "Sharing" },
];

export function ThreadlinePatientWorkspace({ patientId, initialPanel = "story", onBack, location, onLocationChange }: {
  patientId: string; initialPanel?: "story" | "evidence"; onBack(): void;
  location?: WorkspaceLocation; onLocationChange?(next: Partial<WorkspaceLocation>): void;
}) {
  const { state, store, user } = useDemo();
  const [local, setLocal] = useState<WorkspaceLocation>({ panel: initialPanel === "evidence" ? "evidence" : "overview", careSection: "records", reviewOpen: false });
  const observationSnapshot = useRef<RecordSaveSnapshot | null>(null);
  const [observationSaved, setObservationSaved] = useState(false);
  const [savedTarget, setSavedTarget] = useState<(SavedRecordTarget & { token: number }) | null>(null);
  const [recordKind, setRecordKind] = useState<RecordKind | null>(null);
  const [careEntry, setCareEntry] = useState<CareEntry | null>(null);
  const [setupCompleted, setSetupCompleted] = useState(false);
  const careSetupTrigger = useRef<HTMLButtonElement>(null);
  const [clientActionsOpen, setClientActionsOpen] = useState(false);
  const clientActionsId = useId();
  const view = location ?? local;
  const { newStoryIds, ...activity } = useClinicianRecordActivity(state, patientId, user?.role === "clinician" ? user.id : null, view.panel);
  const navigate = (next: Partial<WorkspaceLocation>) => onLocationChange ? onLocationChange(next) : setLocal((current) => ({ ...current, ...next }));
  function revealGoal(goalId: string) { setSavedTarget((previous) => ({ patientId, panel: "goals", section: "records", recordId: goalId, token: (previous?.token ?? 0) + 1 })); navigate({ panel: "goals", reviewOpen: false }); }
  function openObservation() { observationSnapshot.current = snapshotRecordSave(state, patientId, { type: "observation" }); setObservationSaved(false); setRecordKind("observation"); }
  useEffect(() => {
    if (!observationSaved || !observationSnapshot.current) return;
    const target = savedRecordTarget(state, observationSnapshot.current);
    if (!target) return;
    observationSnapshot.current = null; setObservationSaved(false); setRecordKind(null);
    setSavedTarget((previous) => ({ ...target, token: (previous?.token ?? 0) + 1 })); navigate({ panel: "story", reviewOpen: false });
  }, [observationSaved, state, patientId]);
  if (!user) return null;
  const patient = store.patientForUser(state, patientId);
  if (view.reviewOpen) return <ClinicalReviewWorkflow patientId={patientId} onClose={() => navigate({ reviewOpen: false, panel: "reports" })} />;
  const primary = clinicianPrimaryAction(state, patientId);
  const pendingSetup = pendingCareSetupItems(state, patientId);
  const relationship = state.relationships.filter((item) => item.patientId === patientId).sort((a, b) => b.createdAt.localeCompare(a.createdAt));
  const active = relationship.find((item) => item.status === "active" && ["lead_clinician", "clinician"].includes(item.role));
  const previous = relationship.find((item) => item.status === "revoked" && ["lead_clinician", "clinician"].includes(item.role));
  const href = (panel: Panel) => locationHref({ ...homeLocation, ...view, patientId, page: "patients", panel, careSection: panel === "care" ? "records" : view.careSection, reviewOpen: false });
  const selectPanel = (panel: Panel) => { setSetupCompleted(false); navigate({ panel, careSection: panel === "care" ? "records" : view.careSection, reviewOpen: false }); };
  const careActions: { label: string; section: CareSection; entry: CareEntry }[] = [
    { label: "Medication event", section: "treatment", entry: { type: "record", kind: "medication" } },
    { label: "Intervention", section: "interventions", entry: { type: "record", kind: "intervention" } },
    { label: "Service or support activity", section: "interventions", entry: { type: "record", kind: "care_activity" } },
    { label: "Physical health record", section: "physical", entry: { type: "record", kind: "physical" } },
    { label: "Tolerability observation", section: "tolerability", entry: { type: "record", kind: "tolerability" } },
    { label: "Sleep observation", section: "sleep", entry: { type: "participation", kind: "sleep" } },
    { label: "Sleep diary night", section: "sleep", entry: { type: "participation", kind: "sleep_diary" } },
    { label: "Child's contribution", section: "child", entry: { type: "participation", kind: "child_contribution" } },
    { label: "Goal", section: "goals", entry: { type: "goal", kind: "create" } },
    { label: "Clinical information", section: "clinical", entry: { type: "record", kind: "clinical" } },
    { label: "Clinical review marker", section: "records", entry: { type: "record", kind: "review_marker" } },
  ];
  const recordActions = [
    { label: "Observation", onSelect: openObservation },
    ...careActions.map((action) => ({ label: action.label, onSelect: () => {
      navigate({ panel: "care", careSection: action.section, reviewOpen: false });
      setCareEntry(action.entry);
    } })),
  ];
  const clientActions = <>
        <ActionMenu key={`${view.panel}-${view.careSection}`} label="Add care record" actions={recordActions} variant="brand" alignToContainer />
        <RequestMeasureAction key={patientId} patientId={patientId} handleNavigatorReturn />
        {primary && primary.kind !== "review" ? <Button variant="secondary" onClick={() => selectPanel(primary.kind === "shared" ? "evidence" : "overview")}>{primary.label}</Button> : null}
        <Button ref={careSetupTrigger} variant="secondary" aria-haspopup="dialog" onClick={() => navigate({ panel: "care", careSection: "setup", reviewOpen: false })}><SlidersHorizontal className="size-4" aria-hidden="true" />Care setup</Button>
  </>;
  return <PageContainer className={view.panel === "overview" ? "clinician-overview-page" : view.panel === "sharing" ? "py-4 md:py-8" : undefined}>
    <Button variant="ghost" className="-ml-3" onClick={onBack}><ArrowLeft className="h-4 w-4" aria-hidden="true" />Back to Clients</Button>
    <PageHeader className={view.panel === "sharing" ? "mt-3 pb-4 md:pb-6" : "mt-3"} title={patient.givenName}
      description={<div className="flex flex-wrap items-baseline gap-x-4 gap-y-1">
        <p>Age {patient.age}</p>
        {active ? <p>With you since {displayDate(active.createdAt)}{previous ? ` · ${previous.displayName}'s access ended ${displayDate(previous.createdAt)}` : ""}</p> : null}
      </div>}
      actions={view.panel === "sharing" ? <div className="min-w-0">
        <Button variant="secondary" className="md:hidden" aria-expanded={clientActionsOpen} aria-controls={clientActionsId} onClick={() => setClientActionsOpen((open) => !open)}>Client actions<ChevronDown className="size-4" aria-hidden="true" /></Button>
        <div id={clientActionsId} className={`flex-wrap items-center gap-3 md:mt-0 md:flex ${clientActionsOpen ? "mt-3 flex" : "hidden"}`}>{clientActions}</div>
      </div> : clientActions}
      navigation={<><SectionNavigation className="mt-5 clinician-record-navigation" label="Record section" items={tabs.map((tab) => {
        const items = (tab.key in activity ? activity[tab.key as keyof typeof activity] : []).filter((item) => tab.key !== "evidence" || item.key === "outstanding");
        return { value: tab.key, label: tab.label, href: href(tab.key), badge: <RecordActivityBadges items={items} compact />, description: items.length ? items.map((item) => item.description).join("; ") : undefined, compactLabel: items.length ? `${tab.label} · ${items.map((item) => item.key === "new_completed" ? `${item.count} new` : item.label).join(", ")}` : undefined };
      })} value={view.panel} onChange={selectPanel} compactAt="md" />{view.panel === "overview" && pendingSetup.length > 0 ? <CareSetupNotice pendingItems={pendingSetup} className="lg:hidden" onContinue={() => navigate({ panel: "care", careSection: "setup", reviewOpen: false })} /> : null}</>}
    />
    <div>
      {view.panel === "overview" ? <Overview patientId={patientId} onOpen={selectPanel} onOpenGoals={() => navigate({ panel: "goals", reviewOpen: false })} onOpenQuestionnaires={() => navigate({ panel: "evidence", evidenceSection: "requests", reviewOpen: false })} onOpenReviews={() => navigate({ panel: "reports", reviewOpen: false })} onOpenPhysical={() => navigate({ panel: "care", careSection: "physical", reviewOpen: false })} onSetUpMonitoring={() => { navigate({ panel: "care", careSection: "setup", reviewOpen: false }); setCareEntry({ type: "plan" }); }} onReviewParticipation={() => { navigate({ panel: "care", careSection: "setup", reviewOpen: false }); setCareEntry({ type: "participation", kind: "child_settings" }); }} pendingSetup={pendingSetup} setupCompleted={setupCompleted} onAddObservation={openObservation} /> : null}
      {view.panel === "care" ? <CareWorkspace patientId={patientId} onRevealGoal={revealGoal} activityLabel={<RecordActivityBadges items={activity.care.filter((item) => item.key !== "setup_needed")} />} onViewQuestionnaires={() => navigate({ panel: "evidence", evidenceSection: "requests", reviewOpen: false })} onSetupComplete={() => { setSetupCompleted(true); navigate({ panel: "overview", careSection: "records", reviewOpen: false }); }} section={view.careSection} onNavigate={(careSection) => navigate({ careSection })} externalEntry={careEntry} onEntryConsumed={() => setCareEntry(null)} setupReturnFocusRef={careSetupTrigger} emptyRecordAction={<ActionMenu label="Add first care record" actions={recordActions} variant="brand" alignToContainer />} /> : null}
      {view.panel === "goals" ? <GoalsWorkspace key={`${patientId}-${savedTarget?.panel === "goals" ? savedTarget.token : 0}`} focusGoalId={savedTarget?.patientId === patientId && savedTarget.panel === "goals" ? savedTarget.recordId : undefined} patientId={patientId} /> : null}
      {view.panel === "evidence" ? <PatientEvidencePanel patientId={patientId} section={view.evidenceSection} onSectionChange={(evidenceSection) => navigate({ evidenceSection })} /> : null}
      {view.panel === "story" ? <Story key={`${patientId}-${savedTarget?.panel === "story" ? savedTarget.token : 0}`} focusRecordId={savedTarget?.patientId === patientId && savedTarget.panel === "story" ? savedTarget.recordId : undefined} patientId={patientId} newContributionIds={newStoryIds} emptyAction={<ActionMenu label="Add first contribution" actions={recordActions} variant="brand" alignToContainer />} /> : null}
      {view.panel === "messages" ? <ClinicianMessages key={patientId} patientId={patientId} /> : null}
      {view.panel === "sharing" ? <Sharing key={patientId} patientId={patientId} /> : null}
      {view.panel === "reports" ? <ReviewsPanel patientId={patientId} onOpenReview={() => navigate({ panel: "reports", reviewOpen: true })} /> : null}
    </div>
    {recordKind ? <RecordSheet patientId={patientId} kind={recordKind} onSaved={() => setObservationSaved(true)} onClose={() => setRecordKind(null)} /> : null}
  </PageContainer>;
}

function Overview({ patientId, onOpen, onOpenGoals, onOpenQuestionnaires, onOpenReviews, onOpenPhysical, onSetUpMonitoring, onReviewParticipation, pendingSetup, setupCompleted, onAddObservation }: { patientId: string; onOpen(panel: Panel): void; onOpenGoals(): void; onOpenQuestionnaires(): void; onOpenReviews(): void; onOpenPhysical(): void; onSetUpMonitoring(): void; onReviewParticipation(): void; pendingSetup: string[]; setupCompleted: boolean; onAddObservation(): void }) {
  const { state } = useDemo();
  const completionMessage = useRef<HTMLParagraphElement>(null);
  useEffect(() => { if (setupCompleted) completionMessage.current?.focus(); }, [setupCompleted]);
  const patient = state.patients.find((item) => item.id === patientId)!;
  const reviews = state.clinicalReviews.filter((item) => item.patientId === patientId).sort((a, b) => b.reviewedOn.localeCompare(a.reviewedOn));
  const nextReview = authoritativeNextReviewDate(patient);
  const requests = state.measurementRequests.filter((item) => item.patientId === patientId && !["completed", "cancelled", "expired"].includes(item.status));
  const next = requests.sort((a, b) => (a.dueDate ?? "9999").localeCompare(b.dueDate ?? "9999"))[0];
  const physical = duePhysicalChecks(state, patientId)[0];
  const observations = [
    ...state.everydayObservations.filter((item) => item.patientId === patientId).map((item) => ({ id: `observation-${item.id}`, kind: "Observation", date: item.observationDate, text: item.observation, by: item.informant })),
    ...state.strengthReflections.filter((item) => item.patientId === patientId).map((item) => ({ id: `strength-${item.id}`, kind: sentenceLabel(item.category), date: item.observedOn, text: item.reflection, by: item.informant })),
  ].sort((a, b) => b.date.localeCompare(a.date)).slice(0, 3);
  const contributions = threadContributions(state, patientId);
  const multiPeriod = state.relationships.filter((item) => item.patientId === patientId && ["lead_clinician", "clinician"].includes(item.role)).length > 1 || reviews.length > 1;

  return <div className="clinician-overview space-y-7">
    {setupCompleted && pendingSetup.length === 0 ? <p ref={completionMessage} role="status" tabIndex={-1} className="text-sm font-semibold text-success">Care setup complete.</p> : null}
    <div className="clinician-overview-context" aria-label="Care activity">
      <svg className="clinician-overview-rings" aria-hidden="true" viewBox="0 0 340 340"><circle cx="170" cy="170" r="64" /><circle cx="170" cy="170" r="112" /><circle cx="170" cy="170" r="160" /></svg>
      <section aria-labelledby="overview-questionnaires-heading" className="clinician-overview-questionnaires">
        <SectionHeading id="overview-questionnaires-heading" className="clinician-overview-summary">{requests.length ? `${requests.length} questionnaire${requests.length === 1 ? "" : "s"} open` : "No open questionnaires"}</SectionHeading>
        <p className="clinician-overview-questionnaire-detail">{next ? <>{next.displayName}{next.dueDate ? <> is due <time dateTime={next.dueDate}>{displayDate(next.dueDate)}</time>.</> : next.dueLabel ? <> · {next.dueLabel}</> : null}</> : "No questionnaire scheduled."}</p>
        {physical ? <p className="mt-3 text-sm text-warning">Physical check due: {physical.label} · <time dateTime={physical.dueOn}>{displayDate(physical.dueOn)}</time></p> : null}
        <div className="clinician-overview-context-actions"><Button variant="secondary" onClick={onOpenQuestionnaires}>View questionnaires<ChevronRight className="size-4" aria-hidden="true" /></Button>{physical ? <Button variant="ghost" onClick={onOpenPhysical}>View physical health<ChevronRight className="size-4" aria-hidden="true" /></Button> : null}</div>
      </section>
      <Button variant="ghost" aria-label="View reviews" className="clinician-overview-review" onClick={onOpenReviews}>
        <CalendarDays className="clinician-overview-review-icon" aria-hidden="true" />
        <span className="clinician-overview-review-label">Next review</span>
        <span className="clinician-overview-review-date">{nextReview ? <time dateTime={nextReview}>{displayDate(nextReview)}</time> : "No review date recorded"}</span>
        <span className="clinician-overview-review-link">View reviews<ChevronRight className="size-4" aria-hidden="true" /></span>
      </Button>
    </div>
    <div className="clinician-overview-grid">
      <div className="clinician-overview-main">
        <GoalExperience patientId={patientId} compact appearance="overview" readOnly allowCreate={false} onViewAll={onOpenGoals} />
        <section aria-labelledby="overview-observations-heading" className="min-w-0 border-t border-divider pt-6">
          <header className="flex flex-wrap items-center justify-between gap-3">
            <SectionHeading id="overview-observations-heading">What people notice</SectionHeading>
            <Button variant="ghost" onClick={() => onOpen("story")}>View story</Button>
          </header>
          {observations.length ? <DividerList className="clinician-overview-observations">
            {observations.map((item) => <article key={item.id}>
              <time dateTime={item.date} className="clinician-overview-record-date">{displayDate(item.date)}</time>
              <RecordText className="max-w-prose">{item.text}</RecordText>
              <RecordMetadata className="mt-2"><Badge tone="info">{item.kind}</Badge><span>{sentenceLabel(item.by)}</span></RecordMetadata>
            </article>)}
          </DividerList> : <EmptyState compact className="border-t-0" icon={MessageSquareText} title="No observations or strengths yet" description="Record something noticed in everyday life. Each observation keeps the date and the person reporting." action={<Button onClick={onAddObservation}>Record an observation</Button>} />}
        </section>
    <div className="clinician-overview-detail-grid">
        {multiPeriod ? <section aria-label="Contribution overview" className="border-t border-divider pt-6"><ThreadLine contributions={contributions} size="strip" /><p className="mt-2 text-sm font-semibold text-heading">{threadSummary(contributions)}</p><p className="mt-1 text-xs text-text-secondary">Each mark shows that something was recorded. It is not a measure of progress.</p></section> : null}
        <OverviewLatest patientId={patientId} onOpenEvidence={() => onOpen("evidence")} />

    </div>
      </div>
      <aside aria-label="Care overview" className="clinician-overview-care">
        <section aria-labelledby="overview-care-heading">
          <header className="flex flex-col gap-6">
            <div className="min-w-0 space-y-1">
              <SectionHeading id="overview-care-heading">{reviews[0] ? "Continuing care" : "Current care chapter"}</SectionHeading>
              {reviews[0] ? <p className="text-sm text-text-secondary">Since the review on <time dateTime={reviews[0].reviewedOn}>{displayDate(reviews[0].reviewedOn)}</time></p> : null}
            </div>
            <OverviewCareSetup patientId={patientId} pendingItems={pendingSetup} onSetUpMonitoring={onSetUpMonitoring} onReviewParticipation={onReviewParticipation} />
          </header>
        </section>
      </aside>
    </div>

  </div>;
}

function Story({ patientId, emptyAction, newContributionIds, focusRecordId }: { focusRecordId?: string; patientId: string; emptyAction: ReactNode; newContributionIds?: ReadonlySet<string> }) {
  const { state } = useDemo();
  useRevealSavedRecord(focusRecordId);
  const contributions = threadContributions(state, patientId).filter((item) => /^(observation|strength)-/.test(item.id));
  return <div className="space-y-6"><CurrentStoryChapter patientId={patientId} emptyAction={emptyAction} newContributionIds={newContributionIds} /><EarlierChapters state={state} patientId={patientId} audience="clinician" /><Disclosure className="py-5"><summary>Contribution overview</summary><div className="mt-4"><ThreadLine contributions={contributions} size="strip" /><p className="mt-2 text-sm text-heading">{threadSummary(contributions)}</p><p className="mt-1 text-xs text-text-secondary">The markers illustrate the most recent {Math.min(12, contributions.length)} contributions. Shape and spacing do not show elapsed time or clinical progress. The dated chapters contain the record.</p></div></Disclosure></div>;
}

function Sharing({ patientId }: { patientId: string }) {
  return <div className="space-y-6" aria-label="Sharing content">
    <ConnectedProductsPanel patientId={patientId} appearance="page" />
    <div className="border-t border-divider pt-6"><ConsentControls patientId={patientId} appearance="page" /></div>
  </div>;
}
