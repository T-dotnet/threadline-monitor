import { BookOpen, Download, Search } from "lucide-react";
import { useEffect, useRef, useState } from "react";
import type { ReviewReport } from "../domain/model";
import { displayDate } from "../domain/longitudinal";
import { downloadReviewPdf } from "../domain/review";
import { currentChapterStart, sentenceLabel, storyDevelopments, type StoryDevelopment } from "../domain/story";
import { Badge } from "../ui/badge";
import { Button } from "../ui/button";
import { Disclosure } from "../ui/disclosure";
import { EmptyState, SectionHeading } from "../ui/section";
import { RecordFilterField, RecordListControls, RecordSearchField } from "../ui/record-list-controls";
import { RecordMetadata, RecordTimeline, RecordTimelineEntry } from "../ui/record-timeline";
import { EarlierChapters } from "./StoryRecord";
import { GoalExperience } from "./GoalExperience";
import { useDemo } from "./use-demo";

const kinds: Record<StoryDevelopment["kind"], string> = {
  observation: "Observation", strength: "Strength", goal: "Goal update", care: "Care event",
  life: "Service or support activity", shared: "Shared information", review: "Clinical review", measurement: "Measurement",
};

export function FamilyContributionList({ items, label = "Family story contributions" }: { items: StoryDevelopment[]; label?: string }) {
  return <RecordTimeline label={label}>{items.map((item) => <RecordTimelineEntry key={item.id} title={item.title} date={item.date} kind={kinds[item.kind]} source={item.source}>
    {item.detail ? <p className="whitespace-pre-wrap">{item.detail}</p> : null}
  </RecordTimelineEntry>)}</RecordTimeline>;
}

export function FamilyStoryView({ patientId, summaryId, onAddNote }: { patientId: string; summaryId: string | null; onAddNote(): void }) {
  const { state } = useDemo();
  const [kind, setKind] = useState("all");
  const [query, setQuery] = useState("");
  const search = useRef<HTMLInputElement>(null);
  const since = currentChapterStart(state, patientId);
  const developments = storyDevelopments(state, patientId, "family").filter((item) => item.date >= since);
  const term = query.trim().toLocaleLowerCase("en-AU");
  const matching = developments.filter((item) => (kind === "all" || item.kind === kind) && (!term || [kinds[item.kind], item.title, item.detail, sentenceLabel(item.source), displayDate(item.date)].join(" ").toLocaleLowerCase("en-AU").includes(term)));
  const filtered = kind !== "all" || Boolean(term);
  function clear() { setKind("all"); setQuery(""); search.current?.focus(); }
  return <div className="family-story-layout">
    <div className="min-w-0 space-y-8">
      <section aria-labelledby="family-current-chapter">
        <SectionHeading id="family-current-chapter">Current chapter</SectionHeading>
        <p className="mt-2 text-sm leading-6 text-text-secondary">Since {displayDate(since)}. Contributions keep their original dates and sources.</p>
        {developments.length ? <>
          <RecordListControls>
            <RecordFilterField label="Browse story contributions" value={kind} onChange={setKind} options={[{ value: "all", label: "All contributions" }, ...Object.entries(kinds).filter(([value]) => developments.some((item) => item.kind === value)).map(([value, label]) => ({ value, label }))]} />
            <RecordSearchField inputRef={search} label="Search contributions" placeholder="Search your family's story" value={query} onChange={setQuery} />
          </RecordListControls>
          <div className="mt-4 flex flex-wrap items-center justify-between gap-3"><p role="status" className="text-sm text-text-secondary">Showing {matching.length} of {developments.length} contributions.</p>{filtered ? <Button variant="ghost" onClick={clear}>Clear filters</Button> : null}</div>
          {matching.length ? <FamilyContributionList items={matching} /> : <EmptyState className="mt-5" icon={Search} title="No matching contributions" description="Try another contribution type or search, or clear the filters to see the current chapter." action={<Button variant="secondary" onClick={clear}>Clear filters</Button>} />}
        </> : <EmptyState className="mt-5" icon={BookOpen} title="Your story starts with an update" description="Record something you noticed or something going well. It will appear here with its date and source." action={<Button onClick={onAddNote}>Add a note</Button>} />}
      </section>
      <FamilySharedSummaries patientId={patientId} openId={summaryId} />
      <EarlierChapters state={state} patientId={patientId} audience="family" />
    </div>
    <aside aria-label="What matters to your family" className="family-story-support min-w-0"><GoalExperience patientId={patientId} compact appearance="overview" /></aside>
  </div>;
}

export function FamilySharedSummaries({ patientId, openId }: { patientId: string; openId: string | null }) {
  const { state } = useDemo();
  const selected = useRef<HTMLDetailsElement>(null);
  const reports = state.reviewReports.filter((item) => item.patientId === patientId && item.audience === "family" && item.status === "approved" && item.sharingStatus === "shared" && !item.revokedAt)
    .filter((item, _, all) => !all.some((newer) => newer.supersedesId === item.id))
    .sort((a, b) => String(b.sharedAt).localeCompare(String(a.sharedAt)));
  useEffect(() => {
    if (openId && reports.some((item) => item.id === openId) && selected.current) {
      selected.current.open = true;
      selected.current.querySelector("summary")?.focus({ preventScroll: true });
      selected.current.scrollIntoView?.({ block: "center" });
    }
  }, [openId]);
  if (!reports.length) return null;
  return <section aria-labelledby="family-shared-summaries"><SectionHeading id="family-shared-summaries">Shared summaries</SectionHeading><p className="mt-2 text-sm leading-6 text-text-secondary">Approved by your care team and shared with your family.</p><div className="mt-4">{reports.map((report) => <Disclosure key={report.id} ref={report.id === openId ? selected : undefined}><summary><span className="block font-semibold text-heading">{report.title}</span><RecordMetadata className="mt-2"><time dateTime={report.sharedAt ?? report.createdAt}>Shared {displayDate(report.sharedAt ?? report.createdAt)}</time><span aria-hidden="true">·</span><span>Version {report.version}</span><Badge tone="success">Approved</Badge></RecordMetadata></summary><FamilySummaryContent report={report} /></Disclosure>)}</div></section>;
}

function FamilySummaryContent({ report }: { report: ReviewReport }) {
  const { state } = useDemo();
  const [pending, setPending] = useState(false);
  const [error, setError] = useState("");
  const narrative = typeof report.content.familyNarrative === "string" && report.content.familyNarrative.trim() ? report.content.familyNarrative : typeof report.content.whatWasDiscussed === "string" ? report.content.whatWasDiscussed : "";
  const actions = typeof report.content.actions === "string" ? report.content.actions : "";
  const next = typeof report.content.familyNextSteps === "string" ? report.content.familyNextSteps : "";
  async function download() {
    if (pending) return;
    setPending(true); setError("");
    try {
      const patient = state.patients.find((item) => item.id === report.patientId)!;
      const approver = state.users.find((item) => item.id === report.approvedBy)?.displayName ?? "Authorised approver";
      await downloadReviewPdf(report, patient, approver);
    } catch { setError("The summary could not be downloaded. Please try again."); }
    finally { setPending(false); }
  }
  return <div className="mt-5 max-w-prose space-y-5 text-sm leading-7">
    {narrative ? <p className="whitespace-pre-wrap">{narrative}</p> : <p className="text-text-secondary">Download the approved summary to read its full contents.</p>}
    {actions ? <div><h3 className="font-semibold text-heading">Agreed actions</h3><p className="mt-2 whitespace-pre-wrap">{actions}</p></div> : null}
    {next ? <div><h3 className="font-semibold text-heading">What happens next</h3><p className="mt-2 whitespace-pre-wrap">{next}</p></div> : null}
    {error ? <p role="alert" className="text-error">{error}</p> : null}
    <Button variant="secondary" disabled={pending} onClick={() => void download()}><Download className="size-4" aria-hidden="true" />{pending ? "Preparing PDF..." : "Download summary PDF"}</Button>
  </div>;
}
