import { Disclosure } from "../ui/disclosure";
import { ChevronRight, ClipboardList, Clock3, FileCheck2, History, LockKeyhole, Save, Upload } from "lucide-react";
import { useEffect, useMemo, useRef, useState } from "react";
import type { InstrumentDefinition, ResponseState, ResponseValue } from "../domain/instrument";
import type { MeasurementRequest, MeasurementSession } from "../domain/model";
import { isOpenRequest, requestStatusLabel } from "../domain/collection";
import { displayDate } from "../domain/longitudinal";
import { Badge } from "../ui/badge";
import { Button, ButtonLink } from "../ui/button";
import { EmptyState, Section, SectionContent, SectionHeader } from "../ui/section";
import { Input, Select } from "../ui/input";
import { EvidenceInfo } from "../ui/evidence-info";
import { RecordTimeline, RecordTimelineEntry } from "../ui/record-timeline";
import { useDemo } from "./use-demo";
import { QuestionItemRenderer } from "./QuestionItemRenderer";
import { MeasurementPlanPanel } from "./MeasurementPlanPanel";
import { QuestionnaireRequestControls } from "./QuestionnaireRequestControls";
import { ConsolidatedMeasurementTrajectories } from "./ConsolidatedMeasurements";
import { CheckInBurdenPanel } from "./GoalD2Panels";
import { NavigatorEvidenceImport } from "./NavigatorEvidenceImport";
import { EvidenceImportActions } from "./EvidenceImportActions";
import { RequestMeasureAction } from "./RequestMeasureAction";

const navigatorImportEnabled = (import.meta as ImportMeta & { env?: Record<string, string | undefined> }).env?.VITE_NAVIGATOR_IMPORT_ENABLED === "true";
const requestKindLabels: Record<MeasurementRequest["requestKind"], string> = { plan: "Scheduled", ad_hoc: "One-off", review: "Review", family_initiated: "Family initiated" };
const respondentLabels: Record<MeasurementRequest["respondent"], string> = { parent: "Parent", teacher: "Teacher", clinician: "Clinician", child: "Child" };

export function MeasurementPanel({ patientId, showPlan = true, sections = "all", resultId, requestId, autoStart = false, onCloseQuestionnaire, onBusyChange, onEditingChange }: { patientId: string; showPlan?: boolean; sections?: "all" | "requests" | "history"; resultId?: string; requestId?: string; autoStart?: boolean; onCloseQuestionnaire?(): void; onBusyChange?(busy: boolean): void; onEditingChange?(editing: boolean): void }) {
  const demo = useDemo();
  const { state, user } = demo;
  const familyOverview = user?.role === "family" && sections === "all";
  const HistoryContainer = familyOverview ? Disclosure : "div";
  const HistoryHeading = sections === "all" ? "h2" : "h4";
  const [activeSessionId, setActiveSessionId] = useState<string | null>(() => {
    const request = state.measurementRequests.find((item) => item.id === requestId && item.patientId === patientId && item.respondent === "parent" && isOpenRequest(item));
    return user?.role === "family" && request ? state.measurementSessions.find((item) => item.patientId === patientId && item.requestId === request.id && item.contributorId === user.id && ["draft", "in_progress"].includes(item.status))?.id ?? null : null;
  });
  const [notice, setNotice] = useState<string | null>(null);
  const [showAllRequests, setShowAllRequests] = useState(false);
  const [starting, setStarting] = useState(false);
  const attemptedRequest = useRef<string | null>(null);
  const [pendingRequests, setPendingRequests] = useState<Record<string, boolean>>({});
  const hasPendingRequest = Object.values(pendingRequests).some(Boolean);
  const [normContext, setNormContext] = useState<Record<string, { gradeBand: string; normGender: string }>>({});
  const requests = state.measurementRequests.filter((request) => request.patientId === patientId && (!requestId || request.id === requestId) && (user?.role !== "family" || request.respondent === "parent"));
  const sessions = state.measurementSessions.filter((session) => session.patientId === patientId);
  const results = state.measurementResults.filter((result) => result.patientId === patientId && (!resultId || result.id === resultId));
  const imports = state.measurementImports.filter((item) => item.patientId === patientId && !resultId);
  const evidence = state.evidenceImports.filter((item) => item.patientId === patientId);
  const baselines = state.measurementBaselines.filter((item) => item.patientId === patientId);
  const activeSession = sessions.find(({ id }) => id === activeSessionId);
  useEffect(() => { onBusyChange?.(hasPendingRequest || starting); return () => onBusyChange?.(false); }, [hasPendingRequest, starting, onBusyChange]);
  useEffect(() => { onEditingChange?.(Boolean(activeSession)); return () => onEditingChange?.(false); }, [activeSession?.id, onEditingChange]);
  const orderedRequests = sections === "requests" ? [...requests].sort((a, b) => Number(isOpenRequest(b) && b.status !== "draft") - Number(isOpenRequest(a) && a.status !== "draft") || (a.dueDate ?? "9999").localeCompare(b.dueDate ?? "9999") || a.id.localeCompare(b.id)) : requests;
  function resumableSession(request: MeasurementRequest) {
    return isOpenRequest(request) && request.status !== "draft" ? sessions.find((session) => session.requestId === request.id && session.contributorId === user?.id && ["draft", "in_progress"].includes(session.status)) : undefined;
  }
  const visibleRequests = sections === "requests" || showAllRequests ? orderedRequests : orderedRequests.slice(0, 6);
  const RequestContainer = sections === "requests" ? "section" : Section;
  const RequestContent = sections === "requests" ? "div" : SectionContent;
  const hasSwan = requests.some((request) => request.instrumentKey === "swan") || results.some((result) => result.instrumentKey === "swan");
  const hasRcads = requests.some((request) => request.instrumentKey.startsWith("rcads-25")) || results.some((result) => result.instrumentKey.startsWith("rcads-25"));

  async function start(requestId: string, informant: string) {
    try {
      setStarting(true);
      setNotice(null);
      const request = requests.find(({ id }) => id === requestId);
      const definition = state.instrumentDefinitions.find(({ id }) => id === request?.instrumentDefinitionId)?.definition;
      const selectedNorm = normContext[requestId];
      if (definition?.scoring.method === "rcads25_raw_tscore" && (!selectedNorm?.gradeBand || !selectedNorm?.normGender)) throw new Error("Confirm the RCADS-25 grade band and norm reference group before starting.");
      const id = await demo.startMeasurementSession(patientId, requestId, informant, definition?.scoring.method === "rcads25_raw_tscore" ? { rcads25Norm: selectedNorm } : {});
      setActiveSessionId(id);
    } catch (error) { setNotice(message(error)); }
    finally { setStarting(false); }
  }

  useEffect(() => {
    const request = requests.find((item) => item.id === requestId && isOpenRequest(item) && item.status !== "draft");
    const definition = state.instrumentDefinitions.find((item) => item.id === request?.instrumentDefinitionId)?.definition;
    if (autoStart && user?.role === "family" && request && !activeSessionId && attemptedRequest.current !== request.id && definition?.scoring.method !== "rcads25_raw_tscore") {
      attemptedRequest.current = request.id;
      void start(request.id, request.respondent);
    }
  }, [autoStart, requestId, activeSessionId, user?.id]);

  if (requestId && !requests.length) return <EmptyState icon={LockKeyhole} title="This questionnaire is unavailable" description="Return Home to see the questionnaires available to you." action={<ButtonLink href="#/home" variant="brand">Return Home</ButtonLink>} />;
  if (activeSession) return <Questionnaire session={activeSession} onClose={() => { setActiveSessionId(null); onCloseQuestionnaire?.(); }} onBusyChange={onBusyChange} />;
  if (autoStart && starting) return <p role="status" className="py-6 text-sm text-text-secondary">Opening your questionnaire...</p>;

  return (
    <div className="space-y-6">
      {notice ? <div role="status" className="rounded-xl bg-info-light p-4 text-sm text-info">{notice}</div> : null}
      {user?.role === "clinician" && showPlan && sections === "all" ? <MeasurementPlanPanel patientId={patientId} /> : null}
      {user?.role === "clinician" && navigatorImportEnabled && sections !== "requests" && !resultId ? <NavigatorEvidenceImport patientId={patientId} /> : null}
      {sections === "all" && !familyOverview ? <><CheckInBurdenPanel patientId={patientId} /><ConsolidatedMeasurementTrajectories patientId={patientId} /></> : null}

      {sections !== "history" ? <RequestContainer role="region" aria-label="Questionnaire requests" className="min-w-0">
        {sections === "all" ? <SectionHeader><div className="flex flex-wrap items-start justify-between gap-3"><div><h2 className="font-serif text-2xl text-heading">Measurements</h2><p className="mt-1 text-sm text-text-secondary">Youth, caregiver, parent, teacher and clinician perspectives remain separately attributed.</p></div>{hasSwan ? <Badge tone="warning">Interim SWAN</Badge> : hasRcads ? <Badge tone="info">RCADS-25</Badge> : null}</div><EvidenceInfo label="Why these measures matter" explanationKeys={["uc-04-adhd-symptom-scores","uc-05-parent-and-teacher-comparisons","uc-06-functional-impairment-scores","uc-07-emotional-wellbeing-scores","uc-14-clinical-global-impression"]} /></SectionHeader> : null}
        <RequestContent>
          {!requests.length ? <EmptyState className="mt-5" level={4} icon={ClipboardList} title="No questionnaires requested" description={user?.role === "clinician" ? "Request a measure to start collecting responses. Each questionnaire will appear here with the person reporting, due date and status." : "Questionnaires assigned to you will appear here with their due date and status. Your care team manages these requests."} action={user?.role === "clinician" ? <RequestMeasureAction patientId={patientId} variant="brand" /> : undefined} /> : <RecordTimeline label="Questionnaire requests">{visibleRequests.map((request) => {
            const draft = resumableSession(request);
            const definition = state.instrumentDefinitions.find(({ id }) => id === request.instrumentDefinitionId)?.definition;
            const isRcads = definition?.scoring.method === "rcads25_raw_tscore";
            const canComplete = request.status !== "draft" && isOpenRequest(request) && ((user?.role === "family" && request.respondent === "parent") || (user?.role === "clinician" && request.respondent === "child"));
            const selectedNorm = normContext[request.id] ?? { gradeBand: "", normGender: "" };
            const planVersion = state.measurementPlanVersions.find((version) => version.id === request.planVersionId);
            return <RecordTimelineEntry key={request.id} title={request.displayName} date={request.dueDate} dateLabel="Due" dateFallback={request.dueLabel || "No due date recorded"} kind={requestKindLabels[request.requestKind]} informant={respondentLabels[request.respondent]} headingLevel={sections === "all" || user?.role === "family" ? 3 : 4}
              badgePlacement="metadata" badge={<Badge tone={draft ? "info" : request.status === "completed" ? "success" : ["issued", "pending", "overdue"].includes(request.status) ? "warning" : ["cancelled", "expired", "draft"].includes(request.status) ? "neutral" : "info"}>{draft ? "In progress" : requestStatusLabel(request.status)}</Badge>}
              source={request.requestKind === "plan" ? "Monitoring plan" : `${requestKindLabels[request.requestKind]} request`} sourceRecordKey={request.id} sourceLabel="Request details" inlineDisclosure={sections === "requests"}
              actions={sections === "requests" && user?.role === "clinician" ? <QuestionnaireRequestControls request={request} embedded compact className="mt-0" onBusyChange={(busy) => setPendingRequests((current) => current[request.id] === busy ? current : { ...current, [request.id]: busy })} /> : undefined}
              sourceDetails={<dl className="space-y-2"><div><dt className="font-semibold text-heading">Instrument version</dt><dd>{request.instrumentVersion}</dd></div>{request.issuedAt ? <div><dt className="font-semibold text-heading">Issued</dt><dd>{displayDate(request.issuedAt)}</dd></div> : null}{request.completedAt ? <div><dt className="font-semibold text-heading">Completed</dt><dd>{displayDate(request.completedAt)}</dd></div> : null}{planVersion ? <div><dt className="font-semibold text-heading">Monitoring plan version</dt><dd>{planVersion.version}</dd></div> : null}</dl>}>
              {canComplete ? <><Button disabled={hasPendingRequest || starting} onClick={() => draft ? setActiveSessionId(draft.id) : void start(request.id, request.respondent)}>{draft ? "Resume" : request.respondent === "child" ? "Start facilitated" : "Start"}<ChevronRight className="h-4 w-4" aria-hidden="true" /></Button>
              {isRcads && canComplete && !draft ? <div className="mt-4 grid gap-3 rounded-xl bg-workspace-bg p-4 sm:grid-cols-2"><label className="text-sm font-semibold">US grade reference band<Select className="mt-2 min-h-11 w-full rounded-xl border px-3 font-normal" value={selectedNorm.gradeBand} onChange={(event) => setNormContext((current) => ({ ...current, [request.id]: { ...selectedNorm, gradeBand: event.target.value } }))}><option value="">Choose a grade band</option>{["3-4","5-6","7-8","9-10","11-12"].map((value) => <option key={value} value={value}>Grades {value}</option>)}</Select></label><label className="text-sm font-semibold">Published norm reference group<Select className="mt-2 min-h-11 w-full rounded-xl border px-3 font-normal" value={selectedNorm.normGender} onChange={(event) => setNormContext((current) => ({ ...current, [request.id]: { ...selectedNorm, normGender: event.target.value } }))}><option value="">Choose a reference group</option><option value="boys">Boys</option><option value="girls">Girls</option></Select></label><p className="text-xs text-text-secondary sm:col-span-2">These fields select UCLA's published US reference table. They do not change the person's recorded identity and do not provide a clinical interpretation.</p></div> : null}
              </> : null}
            </RecordTimelineEntry>;
          })}</RecordTimeline>}
          {sections === "all" && requests.length > 6 ? <Button variant="ghost" onClick={() => setShowAllRequests((value) => !value)}>{showAllRequests ? "Show fewer requests" : `Show all ${requests.length} requests`}</Button> : null}
          {hasSwan ? <p className="mt-5 rounded-xl border border-warning/20 bg-warning-light p-4 text-sm text-warning">SWAN remains an interim instrument with its own identity and scoring. It is not SNAP-5 and the two are never combined.</p> : null}
        </RequestContent>
      </RequestContainer> : null}

      {sections !== "requests" ? <HistoryContainer className={familyOverview ? undefined : "contents"}>{familyOverview ? <><summary className="text-sm font-semibold text-heading">Results and past responses</summary><div className="mt-5 space-y-6"><CheckInBurdenPanel patientId={patientId} /><ConsolidatedMeasurementTrajectories patientId={patientId} /></div></> : null}<section aria-label="Measurement history" className="min-w-0">
        <header><HistoryHeading className="font-serif text-2xl text-heading">Measurement history</HistoryHeading><EvidenceInfo explanationKey="uc-09-baseline-measurements" /></header>
        <div>
          {!results.length && !imports.length ? <EmptyState compact level={sections === "all" ? 3 : 4} className="border-t-0" icon={History} title={resultId ? "This submission is no longer available." : "No measurements have been collected or imported yet."} description={resultId ? "Return to all submissions to view the records available for this client." : "Collected results and imported measurements will appear here with their original dates, responses and sources."} /> : null}
          {results.length || imports.length ? <RecordTimeline label="Measurement history">
          {imports.map((item) => {
            const original = item.originalImport as any;
            const baseline = baselines.find(({ measurementImportId }) => measurementImportId === item.importId);
            return <RecordTimelineEntry key={item.importId} title={original?.instrument?.displayName ?? item.instrumentKey.toUpperCase()} informant={item.respondent} date={original?.recordedAt ?? item.importedAt} kind="Historical import" source="Historical import" sourceRecordKey={item.importId} headingLevel={sections === "all" ? 3 : 5} badge={baseline ? <Badge tone="success">{baseline.baselineType.replaceAll("_", " ")}</Badge> : undefined}>
              <p>Original source: {item.instrumentKey} {item.instrumentVersion}. Measured at source on {dateLabel(original?.measuredAt ?? original?.recordedAt ?? item.importedAt)}.</p>
              {original?.scoring ? <p className="mt-2">Scoring provenance: {original.scoring.methodologyKey} · {original.scoring.methodologyVersion}. Missing responses treated as zero: no.</p> : null}
              {original?.sharingAuthorisation ? <p className="mt-2">Sharing authorised by {original.sharingAuthorisation.grantedByRole} under reference {original.sharingAuthorisation.reference}.</p> : null}
              <ResponseDetails responses={original?.responses ?? []} />
              {user?.role === "clinician" && !baseline ? <div className="mt-3 flex flex-wrap gap-2"><Button variant="secondary" onClick={() => void demo.confirmMeasurementBaseline(patientId, { measurementImportId: item.importId }, "historical_reference", "Confirmed historical reference")}>Mark historical reference</Button><Button variant="secondary" onClick={() => void demo.confirmMeasurementBaseline(patientId, { measurementImportId: item.importId }, "treatment_baseline", "Clinician-confirmed treatment baseline")}>Establish treatment baseline</Button></div> : null}
            </RecordTimelineEntry>;
          })}
          {results.map((result) => {
            const session = sessions.find(({ id }) => id === result.sessionId);
            const definition = state.instrumentDefinitions.find(({ key, version }) => key === result.instrumentKey && version === result.instrumentVersion)?.definition;
            const baseline = baselines.find(({ resultId }) => resultId === result.id);
            return <RecordTimelineEntry key={result.id} title={definition?.displayName ?? result.instrumentKey.toUpperCase()} informant={result.raterLabel ?? result.informant} date={result.observedOn} kind="Collected in Threadline" source="Collected in Threadline" sourceRecordKey={result.id} headingLevel={sections === "all" ? 3 : 5} badge={baseline ? <Badge tone="success">{baseline.baselineType.replaceAll("_", " ")}</Badge> : undefined}>
              <div className="grid gap-2 sm:grid-cols-2">{Object.entries(result.values).map(([key, value]) => <div key={key} className="rounded-lg bg-primary-light p-3"><p className="text-xs text-text-secondary">{domainLabel(definition, key)}</p><p className="mt-1 text-lg font-semibold text-heading">{value.toFixed(2)}</p></div>)}</div>
              <p className="mt-3">Derived using {result.scoringKey}, version {result.scoringVersion}. This is a recorded change measure, not proof of treatment effect.</p>
              <ResponseDetails responses={session?.responses ?? []} definition={definition} />
              {user?.role === "clinician" && !baseline ? <Button className="mt-3" variant="secondary" onClick={() => void demo.confirmMeasurementBaseline(patientId, { resultId: result.id }, "treatment_baseline", "Clinician-confirmed treatment baseline")}>Establish treatment baseline</Button> : null}
            </RecordTimelineEntry>;
          })}
          </RecordTimeline> : null}
        </div>
      </section>

      {!resultId ? <section aria-label="Historical evidence" className="min-w-0">
        <header><HistoryHeading className="font-serif text-2xl text-heading">Historical evidence</HistoryHeading></header>
        <div className="mt-4">
          <div className="flex flex-wrap gap-3">{evidence.length || sections === "all" ? <Badge tone="info">{evidence.length} Evidence Package{evidence.length === 1 ? "" : "s"}</Badge> : null}{imports.length || sections === "all" ? <Badge tone="info">{imports.length} measurement import{imports.length === 1 ? "" : "s"}</Badge> : null}</div>{sections === "history" && !evidence.length && !imports.length ? <EmptyState compact level={4} className="border-t-0" icon={Upload} title="No imported evidence yet" description="Preview an Evidence Package or a synthetic ecosystem measurement below. Imported records keep their original dates and sources." /> : null}
          <p className="mt-4 text-sm text-text-secondary">Imports require exact patient matching, a versioned contract, a verified checksum, authorised transfer scope, and duplicate-safe source identifiers.</p>
          {evidence.map((item) => <EvidencePackageHistory key={item.packageId} item={item} patientId={patientId} />)}
          <div className="mt-5"><EvidenceImportActions patientId={patientId} onBusyChange={onBusyChange} /></div>
        </div>
      </section> : null}</HistoryContainer> : null}
    </div>
  );
}

function EvidencePackageHistory({ item, patientId }: { item: any; patientId: string }) {
  const demo = useDemo();
  const [notes, setNotes] = useState<Record<string, string>>({});
  const items = demo.state.evidenceImportItems.filter((entry) => entry.patientId === patientId && entry.evidenceImportId === item.id);
  const source = item.originalPackage as any;
  return <Disclosure className="mt-4 py-4"><summary className="cursor-pointer font-semibold">{item.sourceSystem} · version {item.sourceVersion}</summary><p className="mt-3 text-sm text-text-secondary">Imported {dateLabel(item.importedAt)}. The sealed source snapshot, original dates and informants are retained unchanged.</p>{source?.sharingAuthorisation ? <p className="mt-2 text-xs text-text-secondary">Sharing reference: {source.sharingAuthorisation.reference} · package seal v{source.seal?.version}</p> : null}<div className="mt-4 space-y-3">{items.map((entry) => <div key={entry.id} className="rounded-xl bg-workspace-bg p-3"><div className="flex flex-wrap items-start justify-between gap-2"><div><Badge tone="info" className="whitespace-normal break-words capitalize">{entry.category.replaceAll("_", " ")}</Badge><p className="mt-1 text-xs text-text-secondary">{String((entry.informant as any).displayLabel ?? (entry.informant as any).role ?? "Source")} · {dateLabel(entry.observedAt ?? entry.recordedAt)} · {entry.provenance.replaceAll("_", " ")}</p></div><Badge tone={entry.relevanceStatus === "relevant" ? "success" : "warning"}>{entry.relevanceStatus.replaceAll("_", " ")}</Badge></div><p className="mt-2 text-sm text-text-secondary">{String((entry.payload as any).summary ?? "Structured source item retained.")}</p>{demo.user?.role === "clinician" ? <div className="mt-3 flex flex-wrap gap-2"><Button variant="ghost" onClick={() => void demo.reviewEvidenceImportItem(entry.id, "relevant")}>Still relevant</Button><Input className="max-w-xs" value={notes[entry.id] ?? ""} onChange={(event) => setNotes((value) => ({ ...value, [entry.id]: event.target.value }))} placeholder="Reason for update or gap" /><Button variant="ghost" disabled={!notes[entry.id]?.trim()} onClick={() => void demo.reviewEvidenceImportItem(entry.id, "requires_update", notes[entry.id])}>Needs updating</Button><Button variant="ghost" disabled={!notes[entry.id]?.trim()} onClick={() => void demo.reviewEvidenceImportItem(entry.id, "missing", notes[entry.id])}>Missing</Button></div> : null}</div>)}</div></Disclosure>;
}

function Questionnaire({ session, onClose, onBusyChange }: { session: MeasurementSession; onClose(): void; onBusyChange?(busy: boolean): void }) {
  const { state, saveMeasurementResponse, submitMeasurementSession } = useDemo();
  const stored = state.measurementSessions.find(({ id }) => id === session.id) ?? session;
  const definitionRecord = state.instrumentDefinitions.find(({ key, version }) => key === stored.instrumentKey && version === stored.instrumentVersion);
  const definition = definitionRecord?.definition;
  const [index, setIndex] = useState(() => Math.min(stored.responses.length, Math.max((definition?.items.length ?? 1) - 1, 0)));
  const [saving, setSaving] = useState(false);
  useEffect(() => { onBusyChange?.(saving); return () => onBusyChange?.(false); }, [saving, onBusyChange]);
  const [notice, setNotice] = useState<string | null>(null);
  const [observedOn, setObservedOn] = useState(new Date().toISOString().slice(0, 10));
  const answered = useMemo(() => stored.responses.filter(({ state }) => state === "answered").length, [stored.responses]);
  if (!definition) return <Section><SectionContent className=""><p>Frozen instrument definition is unavailable.</p><Button className="mt-4" onClick={onClose}>Back</Button></SectionContent></Section>;
  const item = definition.items[index];
  const response = stored.responses.find(({ itemKey }) => item.key === itemKey);
  const isRcads = definition.scoring.method === "rcads25_raw_tscore";
  const responseComplete = isRcads ? stored.responses.length === definition.items.length : answered === definition.items.length;

  async function save(state: ResponseState, rawValue: ResponseValue) {
    setSaving(true); setNotice(null);
    try { await saveMeasurementResponse(stored.id, item.key, state, rawValue); }
    catch (error) { setNotice(message(error)); }
    finally { setSaving(false); }
  }

  async function submit() {
    setSaving(true); setNotice(null);
    try { await submitMeasurementSession(stored.id, observedOn); onClose(); }
    catch (error) { setNotice(message(error)); setSaving(false); }
  }

  return <Section>
    <SectionHeader><div className="flex flex-wrap items-start justify-between gap-4"><div><Badge tone="info">{stored.informant}</Badge><h2 className="mt-3 font-serif text-3xl text-heading">{definition.displayName}</h2><p className="mt-2 text-sm text-text-secondary">Item {index + 1} of {definition.items.length} · {answered} answered</p></div><Button variant="ghost" disabled={saving} onClick={onClose}>Save and close</Button></div></SectionHeader>
    <SectionContent>
      <div className="h-1.5 overflow-hidden rounded-full bg-primary-light"><div className="h-full bg-primary transition-all" style={{ width: `${((index + 1) / definition.items.length) * 100}%` }} /></div>
      {index === 0 ? <div className="mt-6 rounded-xl bg-info-light p-4 text-sm text-info">{definition.instructions.join(" ")}</div> : null}
      <div className="mt-7"><QuestionItemRenderer item={item} response={response} promptPrefix={definition.key === "swan" ? "Compared with other children the same age, how well does this child:" : undefined} readOnly={saving} onAnswer={(value) => void save("answered", value)} /></div>
      {index === definition.items.length - 1 && definition.completionText?.length ? <div className="mt-5 space-y-2 rounded-xl bg-workspace-bg p-4 text-xs text-text-secondary">{definition.completionText.map((text) => <p key={text}>{text}</p>)}</div> : null}
      <Disclosure className="mt-5 py-4"><summary className="cursor-pointer text-sm font-semibold text-text-secondary">Cannot provide an answer</summary><p className="mt-2 text-sm text-text-secondary">Record why this response is missing. Missing responses are never converted to zero. {isRcads ? "UCLA's published proration limits are applied only when the response remains scoreable." : "This definition cannot be scored until every required item is answered."}</p><div className="mt-3 flex flex-wrap gap-2">{(isRcads ? ["nil", "not_collected"] as const : ["nil", "not_applicable", "not_collected"] as const).map((state) => <Button key={state} variant="secondary" onClick={() => void save(state, null)}>{state.replaceAll("_", " ")}</Button>)}</div></Disclosure>
      {notice ? <p role="alert" className="mt-4 rounded-xl bg-error-light p-3 text-sm text-error">{notice}</p> : null}
      <div className="mt-7 flex flex-wrap items-center justify-between gap-3"><div className="flex items-center gap-2 text-sm text-text-secondary">{saving ? <Clock3 className="h-4 w-4" /> : <Save className="h-4 w-4" />} {saving ? "Saving..." : `Saved ${dateTimeLabel(stored.savedAt)}`}</div><div className="flex min-w-0 flex-wrap gap-2"><Button variant="secondary" disabled={index === 0} onClick={() => setIndex((value) => value - 1)}>Previous</Button>{index < definition.items.length - 1 ? <Button disabled={!response || saving} onClick={() => setIndex((value) => value + 1)}>Next</Button> : <div className="flex min-w-0 flex-wrap items-end gap-2"><Input aria-label="Observation date" type="date" value={observedOn} onChange={(event) => setObservedOn(event.target.value)} className="min-h-11 w-auto min-w-0 flex-1 rounded-xl border border-divider px-3" /><Button disabled={!responseComplete || saving} onClick={() => void submit()}><FileCheck2 className="h-4 w-4" /> Submit</Button></div>}</div></div>
      <p className="mt-5 text-xs text-text-secondary">{definition.sourceCitation} Private synthetic demonstrator use only.</p>
    </SectionContent>
  </Section>;
}

function ResponseDetails({ responses, definition }: { responses: any[]; definition?: InstrumentDefinition }) {
  return <Disclosure className="mt-3 py-3"><summary className="cursor-pointer font-semibold text-heading">Inspect original responses</summary><div className="mt-3 space-y-2">{responses.map((response) => <div key={response.itemKey} className="grid min-w-0 grid-cols-[minmax(0,1fr)_auto] gap-3 border-b border-divider pb-2 last:border-0"><span>{definition?.items.find(({ key }) => key === response.itemKey)?.prompt ?? response.itemKey}</span><span className="font-semibold text-heading">{response.state === "answered" ? String(response.rawValue) : response.state.replaceAll("_", " ")}</span></div>)}</div></Disclosure>;
}

function domainLabel(definition: InstrumentDefinition | undefined, key: string) {
  const rcadsLabels: Record<string, string> = { depression_raw: "Depression raw score", anxiety_raw: "Anxiety raw score", total_raw: "Combined raw score", depression_t: "Depression T-score", anxiety_t: "Anxiety T-score", total_t: "Combined T-score" };
  return rcadsLabels[key] ?? definition?.domains.find((domain) => domain.key === key)?.label ?? key.replaceAll("_", " ");
}
function dateLabel(value: string) { return new Date(value.length === 10 ? `${value}T00:00:00` : value).toLocaleDateString("en-AU", { day: "numeric", month: "short", year: "numeric" }); }
function dateTimeLabel(value: string) { return new Date(value).toLocaleTimeString("en-AU", { hour: "numeric", minute: "2-digit" }); }
function message(error: unknown) { return error instanceof Error ? error.message : "The operation could not be completed."; }
