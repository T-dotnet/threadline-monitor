import { ClipboardList } from "lucide-react";
import { formatMeasurementValue } from "../domain/presentation";
import { useId } from "react";
import { displayDate } from "../domain/longitudinal";
import { storyMeasurementComparisons, type StoryMeasurementComparison } from "../domain/story";
import { Button } from "../ui/button";
import { RecordHeading, RecordMetadata } from "../ui/record-timeline";
import { DividerList, EmptyState, SectionHeading } from "../ui/section";
import { useDemo } from "./use-demo";

export type { OverviewRecordKind } from "./OverviewCareRecords";

export function OverviewLatest({ patientId, onOpenEvidence }: { patientId: string; onOpenEvidence(): void }) {
  const { state } = useDemo();
  const headingId = useId();
  const comparisons = storyMeasurementComparisons(state, patientId).slice(0, 3);

  return <section aria-labelledby={headingId} className="min-w-0 border-t border-divider pt-6">
    <header className="flex flex-wrap items-start justify-between gap-3">
      <SectionHeading id={headingId}>Latest results</SectionHeading>
      <Button variant="ghost" onClick={onOpenEvidence}>All results</Button>
    </header>

    {comparisons.length ? <DividerList className="mt-1">
      {comparisons.map((item) => <MeasurementSummary key={item.key} item={item} />)}
    </DividerList> : <EmptyState compact className="border-t-0" icon={ClipboardList} title="No questionnaire results yet" description="Import earlier evidence or collect questionnaire responses. The latest results will appear here with their dates and sources." action={<Button onClick={onOpenEvidence}>Open evidence</Button>} />}

    {comparisons.length ? <p className="mt-3 max-w-prose text-xs leading-5 text-text-secondary">Descriptive only. Changes do not establish a treatment effect. Threadline does not interpret results.</p> : null}
  </section>;
}

function MeasurementSummary({ item }: { item: StoryMeasurementComparison }) {
  return <article className="grid min-w-0 grid-cols-2 items-start gap-x-6 gap-y-4 py-5 sm:grid-cols-[minmax(0,1.8fr)_minmax(0,0.7fr)_minmax(0,1fr)]">
    <div className="col-span-2 min-w-0 space-y-1 sm:col-span-1">
      <RecordHeading>{item.domain}</RecordHeading>
      <RecordMetadata><span>{item.instrumentName}</span><span aria-hidden="true">·</span><span>{item.rater}</span></RecordMetadata>
    </div>
    <dl className="min-w-0">
      <dt className="text-xs leading-5 text-text-secondary">Latest score</dt>
      <dd className="mt-1"><span className="text-lg font-semibold tabular-nums leading-6 text-heading">{formatMeasurementValue(item.latest.value)}</span><span className="mt-1 block text-xs leading-5 text-text-secondary">Collected <time dateTime={item.latest.date}>{displayDate(item.latest.date)}</time></span></dd>
    </dl>
    <dl className="min-w-0"><dt className="text-xs leading-5 text-text-secondary">Previous score</dt><dd className="mt-1">{item.previous ? <><span className="text-lg font-semibold tabular-nums leading-6 text-heading">{formatMeasurementValue(item.previous.value)}</span><time dateTime={item.previous.date} className="mt-1 block text-xs leading-5 text-text-secondary">{displayDate(item.previous.date)}</time></> : <span className="text-sm leading-6 text-text-secondary">First compatible result</span>}</dd></dl>
  </article>;
}
