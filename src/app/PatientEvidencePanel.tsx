import { EmptyState, SectionHeading } from "../ui/section";
import { ChevronRight, ClipboardList, Search } from "lucide-react";
import { useEffect, useId, useRef, useState } from "react";
import { outstandingCheckInWorkload } from "../domain/check-in-burden";
import { displayDate, measurementDomainLabel, measurementSeries, trajectoryPointPositions, trajectoryScale, type MeasurementSeries } from "../domain/longitudinal";
import { instrumentName, roleName, scoreMethodName, formatMeasurementValue } from "../domain/presentation";
import { Button } from "../ui/button";
import { Badge } from "../ui/badge";
import { EvidenceInfo } from "../ui/evidence-info";
import { RecordHeading, RecordMetadata, RecordTimeline } from "../ui/record-timeline";
import { DisclosureTrigger } from "../ui/inline-disclosure";
import { RecordFilterField, RecordSearchField } from "../ui/record-list-controls";
import { Modal } from "../ui/modal";
import { MeasurementPanel } from "./MeasurementPanel";
import { QuestionnairesDialog } from "./QuestionnairesDialog";
import { RequestMeasureAction } from "./RequestMeasureAction";
import { useDemo } from "./use-demo";

export type EvidenceSection = "results" | "requests" | "history";

export function PatientEvidencePanel({ patientId, section, onSectionChange }: {
  patientId: string;
  section?: EvidenceSection; onSectionChange?(section: EvidenceSection): void;
}) {
  const { state, user } = useDemo();
  const [questionnairesOpen, setQuestionnairesOpen] = useState(section === "requests");
  const questionnairesTrigger = useRef<HTMLButtonElement>(null);
  const [showAll, setShowAll] = useState(false);
  const [query, setQuery] = useState("");
  const [measureFilter, setMeasureFilter] = useState("");
  const [personFilter, setPersonFilter] = useState("");
  const search = useRef<HTMLInputElement>(null);
  const [responseResultId, setResponseResultId] = useState<string | null>(null);
  const responseTrigger = useRef<HTMLElement | null>(null);
  const series = measurementSeries(state.measurementResults.filter((item) => item.patientId === patientId))
    .sort((a, b) => b.points.at(-1)!.date.localeCompare(a.points.at(-1)!.date) || a.key.localeCompare(b.key));
  const entries = series.map((item) => {
    const latest = item.points.at(-1)!;
    const result = latest.result;
    const definition = state.instrumentDefinitions.find((definition) => definition.key === result.instrumentKey && definition.version === result.instrumentVersion);
    const domainKey = item.key.split("|")[4];
    const domain = definition?.definition.domains?.find((domain) => domain.key === domainKey)?.label ?? measurementDomainLabel(result.instrumentKey, domainKey);
    const measure = definition?.displayName ?? instrumentName(result.instrumentKey);
    const person = result.raterLabel ?? roleName(result.informant);
    const personKey = JSON.stringify([result.informant, result.raterKey ?? null]);
    return { series: item, measure, measureKey: result.instrumentKey, person, personKey,
      searchText: [measure, domain, person, roleName(result.informant), displayDate(latest.date), latest.date].join(" ").toLocaleLowerCase("en-AU") };
  });
  const measureOptions = [...new Map(entries.map((item) => [item.measureKey, { value: item.measureKey, label: item.measure }])).values()].sort((a, b) => a.label.localeCompare(b.label));
  const personOptions = [...new Map(entries.map((item) => [item.personKey, { value: item.personKey, label: item.person }])).values()].sort((a, b) => a.label.localeCompare(b.label));
  const term = query.trim().replace(/\s+/g, " ").toLocaleLowerCase("en-AU");
  const matching = entries.filter((item) => (!measureFilter || item.measureKey === measureFilter) && (!personFilter || item.personKey === personFilter) && (!term || item.searchText.includes(term)));
  const visible = showAll ? matching : matching.slice(0, 6);
  const hasFilters = Boolean(query.trim() || measureFilter || personFilter);
  const workload = outstandingCheckInWorkload(state, patientId);
  const outstanding = workload.openRequests.length;
  useEffect(() => { setShowAll(false); setResponseResultId(null); }, [patientId]);
  useEffect(() => { setQuestionnairesOpen(section === "requests"); }, [patientId, section]);
  useEffect(() => { setQuery(""); setMeasureFilter(""); setPersonFilter(""); }, [patientId]);
  function openResponses(resultId: string, trigger: HTMLButtonElement) {
    responseTrigger.current = trigger;
    setResponseResultId(resultId);
  }

  function openQuestionnaires() { setQuestionnairesOpen(true); onSectionChange?.("requests"); }
  function closeQuestionnaires() { setQuestionnairesOpen(false); onSectionChange?.("results"); }
  function clearFilters() { setQuery(""); setMeasureFilter(""); setPersonFilter(""); setShowAll(false); search.current?.focus(); }

  return <section aria-label="Patient evidence" className="min-w-0">
    <header className="mb-5 min-w-0">
      <div className="flex min-w-0 flex-wrap items-baseline justify-between gap-x-4 gap-y-2 text-sm font-normal leading-6">
        <SectionHeading>Evidence</SectionHeading>
        <Button ref={questionnairesTrigger} variant="ghost" className="px-0 py-0 hover:bg-transparent" aria-haspopup="dialog" onClick={openQuestionnaires}><Badge tone={outstanding ? "warning" : "neutral"}>{outstanding ? `${outstanding} outstanding evidence collection${outstanding === 1 ? "" : "s"}` : "Evidence collections"}</Badge></Button>
      </div>
      <p className="mt-2 max-w-2xl text-sm leading-6 text-text-secondary">Results and questionnaires, with each person's perspective kept separate.</p>
    </header>
    <div className="min-w-0">
        <h3 className="sr-only">Latest results</h3>
        {series.length ? <>
          <div role="group" aria-label="Search and filter results" className="mt-5 grid min-w-0 gap-4 border-y border-divider py-5 md:grid-cols-[minmax(0,2fr)_minmax(0,1fr)_minmax(0,1fr)]">
            <RecordSearchField inputRef={search} label="Search results" placeholder="Search measure, domain, person or date" value={query} onChange={(value) => { setQuery(value); setShowAll(false); }} />
            <RecordFilterField label="Measure" value={measureFilter} onChange={(value) => { setMeasureFilter(value); setShowAll(false); }} options={[{ value: "", label: "All measures" }, ...measureOptions]} />
            <RecordFilterField label="Person reporting" value={personFilter} onChange={(value) => { setPersonFilter(value); setShowAll(false); }} options={[{ value: "", label: "All people" }, ...personOptions]} />
          </div>
          <div className="mt-3 flex min-w-0 flex-wrap items-center justify-between gap-x-4 gap-y-1">
            <p role="status" className="text-sm text-text-secondary">Showing {visible.length} of {matching.length} results{hasFilters ? ` (${series.length} total)` : ""}.</p>
            {hasFilters && matching.length ? <Button variant="ghost" onClick={clearFilters}>Clear filters</Button> : null}
          </div>
          {matching.length ? <>
            <RecordTimeline label="Latest measurement results">{visible.map((item) => <LatestResult key={item.series.key} series={item.series} onViewResponses={openResponses} />)}</RecordTimeline>
            {matching.length > 6 ? <Button variant="ghost" className="mt-3" onClick={() => setShowAll((value) => !value)}>{showAll ? "Show fewer results" : `Show all ${matching.length} results`}</Button> : null}
          </> : <EmptyState className="mt-5" level={4} icon={Search} title="No matching results" description="Try another search, measure or person, or clear your filters." action={<Button variant="secondary" onClick={clearFilters}>Clear filters</Button>} />}
        </> : <EmptyState className="mt-5" level={4} icon={ClipboardList} title="No submitted results yet" description={user?.role === "clinician" ? "View questionnaires or import existing evidence. Submitted results will appear here with the observation date and person reporting. Missing responses are not treated as zero." : "Completed questionnaires will appear here with the observation date and person reporting. Missing responses are not treated as zero."} action={<><Button variant="brand" aria-haspopup="dialog" onClick={openQuestionnaires}>View questionnaires</Button>{user?.role === "clinician" ? <RequestMeasureAction patientId={patientId} mode="import" variant="secondary" /> : null}</>} />}
        <div className="mt-5"><EvidenceInfo label="About these measures" explanationKeys={["uc-04-adhd-symptom-scores", "uc-05-parent-and-teacher-comparisons", "uc-06-functional-impairment-scores", "uc-07-emotional-wellbeing-scores", "uc-14-clinical-global-impression"]} /></div>
    </div>
    {questionnairesOpen ? <QuestionnairesDialog key={patientId} patientId={patientId} returnFocusRef={questionnairesTrigger} onClose={closeQuestionnaires} onNavigateAway={() => setQuestionnairesOpen(false)} /> : null}
    {responseResultId ? <Modal title="Original submission" context={state.patients.find((item) => item.id === patientId)?.givenName} returnFocusRef={responseTrigger} onClose={() => setResponseResultId(null)}>
      <MeasurementPanel patientId={patientId} showPlan={false} sections="history" resultId={responseResultId} />
    </Modal> : null}
  </section>;
}

function LatestResult({ series, onViewResponses }: { series: MeasurementSeries; onViewResponses(resultId: string, trigger: HTMLButtonElement): void }) {
  const { state } = useDemo();
  const id = useId();
  const [showHistory, setShowHistory] = useState(false);
  const [showSource, setShowSource] = useState(false);
  const latest = series.points.at(-1)!;
  const result = latest.result;
  const domainKey = series.key.split("|")[4];
  const definition = state.instrumentDefinitions.find((item) => item.key === result.instrumentKey && item.version === result.instrumentVersion);
  const domain = definition?.definition.domains?.find((item) => item.key === domainKey)?.label ?? measurementDomainLabel(result.instrumentKey, domainKey);
  const person = result.raterLabel ?? roleName(result.informant);
  return <li className="grid min-w-0 gap-2 py-5 sm:grid-cols-[8rem_minmax(0,1fr)] sm:gap-3">
    <time dateTime={result.observedOn} className="text-xs leading-[1.5] text-text-secondary sm:pt-1">{displayDate(result.observedOn)}</time>
    <article className="@container min-w-0">
      <div className="grid min-w-0 gap-5 @min-[36rem]:grid-cols-[minmax(0,1fr)_18rem] @min-[36rem]:items-center @min-[36rem]:gap-8">
        <div className="min-w-0">
          <div className="flex min-w-0 items-start justify-between gap-5">
            <header className="min-w-0">
              <RecordHeading level={4}>{domain}</RecordHeading>
              <RecordMetadata className="mt-1.5"><Badge tone="info">{definition?.displayName ?? instrumentName(result.instrumentKey)}</Badge><span aria-hidden="true">·</span><span>{person}</span></RecordMetadata>
            </header>
            <p className="shrink-0 text-right"><span className="block text-xs leading-5 text-text-secondary">Latest value: </span><span className="mt-1 block text-3xl font-semibold leading-9 tabular-nums text-heading">{formatMeasurementValue(latest.value)}</span></p>
          </div>
    <div className="mt-2 flex flex-wrap items-center gap-x-6 text-sm">
      <DisclosureTrigger label="History" accessibleLabel={`History for ${domain}, ${person}`} expanded={showHistory} panelId={`${id}-history`} onToggle={() => setShowHistory((value) => !value)} />
      <DisclosureTrigger label="Source" accessibleLabel={`Source for ${domain}, ${person}, version ${result.instrumentVersion}`} expanded={showSource} panelId={`${id}-source`} onToggle={() => setShowSource((value) => !value)} />
    </div>
        </div>
        <div className="min-w-0 border-t border-divider pt-4 @min-[36rem]:border-l @min-[36rem]:border-t-0 @min-[36rem]:pl-6 @min-[36rem]:pt-0">
          <SeriesTrajectory series={series} domain={domain} person={person} />
        </div>
      </div>
    {showHistory ? <div id={`${id}-history`} role="region" aria-label={`History for ${domain}, ${person}`} className="mt-5 overflow-x-auto border-t border-divider pt-4 text-sm">
      <table className="w-full text-left text-sm">
        <caption className="pb-3 text-left font-semibold text-heading">Measurements over time for {domain}, {person}</caption>
        <thead><tr className="border-b border-divider text-text-secondary"><th scope="col" className="pb-2 pr-3 font-medium">Observed</th><th scope="col" className="pb-2 pr-3 font-medium">Value</th><th scope="col" className="pb-2 font-medium"><span className="sr-only">Original submission</span></th></tr></thead>
        <tbody>{series.points.toReversed().map((point) => <tr key={point.id} className="border-b border-divider"><td className="py-2 pr-3 text-text-secondary"><time dateTime={point.date}>{displayDate(point.date)}</time></td><td className="py-2 pr-3 font-semibold tabular-nums text-heading">{formatMeasurementValue(point.value)}</td><td className="py-2 text-right"><Button variant="ghost" onClick={(event) => onViewResponses(point.result.id, event.currentTarget)}>View responses<span className="sr-only"> for {domain}, {person}, {displayDate(point.date)}</span><ChevronRight className="size-4" aria-hidden="true" /></Button></td></tr>)}</tbody>
      </table>
    </div> : null}
    {showSource ? <div id={`${id}-source`} role="region" aria-label={`Source for ${domain}, ${person}`} className="mt-5 border-t border-divider pt-4 text-sm">
      <dl className="grid gap-4 sm:grid-cols-2"><div><dt className="font-semibold text-heading">Instrument</dt><dd className="mt-1 text-text-secondary">{definition?.displayName ?? instrumentName(result.instrumentKey)} · Version {result.instrumentVersion}</dd></div><div><dt className="font-semibold text-heading">Scoring method</dt><dd className="mt-1 text-text-secondary">{scoreMethodName(result.scoringKey)} · Version {result.scoringVersion}</dd></div><div><dt className="font-semibold text-heading">Source</dt><dd className="mt-1 text-text-secondary">{result.sourceKind === "historical_import" ? "Historical import" : "Collected in Threadline"}</dd></div><div><dt className="font-semibold text-heading">Record reference</dt><dd className="mt-1 break-all text-text-secondary">{result.id}</dd></div></dl>
      <p className="mt-3 max-w-2xl text-xs leading-5 text-text-secondary">Different instruments, versions, scoring methods and individual raters remain separate. Recorded changes do not establish a treatment effect.</p>
    </div> : null}
    </article>
  </li>;
}

/** One small SVG per visible compatible series. Percentage x coordinates keep real date spacing;
 * HTML labels and fixed-height marks remain legible on mobile without a chart runtime or hover. */
function SeriesTrajectory({ series, domain, person }: { series: MeasurementSeries; domain: string; person: string }) {
  const first = series.points[0];
  const latest = series.points.at(-1)!;
  const scale = trajectoryScale(series);
  const midpoint = (scale.minimum + scale.maximum) / 2;
  const hasTimeRange = first.date !== latest.date;
  const points = trajectoryPointPositions(series);
  const x = (position: number) => `${hasTimeRange ? 4 + position * 0.92 : 50}%`;
  const y = (position: number) => 6 + position * 0.52;
  const tick = (value: number) => Number(value.toFixed(2)).toString();
  const label = `${domain} over time, ${person}. ${series.points.length} ${series.points.length === 1 ? "observation" : "observations"}. Latest value ${formatMeasurementValue(latest.value)} on ${displayDate(latest.date)}.`;
  return <figure className="min-w-0">
    <figcaption className="mb-2 flex flex-wrap items-baseline justify-between gap-2 text-xs text-text-secondary"><span className="font-semibold text-heading">Over time</span><span>{series.points.length === 1 ? "One observation" : `${series.points.length} observations`}</span></figcaption>
    <div className="grid grid-cols-[2rem_minmax(0,1fr)] gap-2">
      <div aria-hidden="true" className="relative h-16 text-right text-[11px] tabular-nums text-text-secondary"><span className="absolute right-0 top-0">{tick(scale.maximum)}</span><span className="absolute right-0 top-1/2 -translate-y-1/2">{tick(midpoint)}</span><span className="absolute bottom-0 right-0">{tick(scale.minimum)}</span></div>
      <div className="min-w-0">
        <svg width="100%" height="64" role="img" aria-label={label}>
          {[6, 32, 58].map((position) => <line key={position} x1="0%" x2="100%" y1={position} y2={position} stroke="var(--color-divider)" strokeWidth="0.75" shapeRendering="crispEdges" />)}
          {hasTimeRange ? points.slice(1).map((point, index) => <line key={`line-${point.id}`} x1={x(points[index].x)} x2={x(point.x)} y1={y(points[index].y)} y2={y(point.y)} stroke="var(--color-primary)" strokeWidth="2" strokeLinecap="round" />) : null}
          {points.map((point, index) => <circle key={point.id} cx={x(point.x)} cy={y(point.y)} r={index === points.length - 1 ? 3.5 : 3} fill={index === points.length - 1 ? "var(--color-primary)" : "var(--color-surface)"} stroke="var(--color-primary)" strokeWidth="1.5" />)}
        </svg>
        <div aria-hidden="true" className={`mt-1 flex gap-2 text-[11px] leading-4 text-text-secondary ${hasTimeRange ? "justify-between" : "justify-center"}`}><time dateTime={first.date}>{displayDate(first.date)}</time>{hasTimeRange ? <time dateTime={latest.date}>{displayDate(latest.date)}</time> : null}</div>
      </div>
    </div>
  </figure>;
}
