import type { StoryDevelopment } from "../domain/story";
import { displayDate } from "../domain/longitudinal";
import { storyContributionDetails } from "../domain/story-contribution-details";
import { Badge } from "../ui/badge";
import { LabelValue, LabelValueList } from "../ui/label-value";
import { RecordNarrative, RecordTimelineEntry } from "../ui/record-timeline";
import { useDemo } from "./use-demo";

const kinds: Record<StoryDevelopment["kind"], string> = {
  care: "Care event", measurement: "Measurement", observation: "Observation", strength: "Strength",
  goal: "Goal update", life: "Service or support activity", shared: "Shared information", review: "Clinical review",
};

export function StoryContributionEntry({ item, isNew = false }: { item: StoryDevelopment; isNew?: boolean }) {
  const { state } = useDemo();
  const details = storyContributionDetails(state, item);
  return <RecordTimelineEntry recordId={item.id} title={item.title} date={item.date} kind={item.kind !== "strength" && item.title.trim().toLocaleLowerCase("en-AU") === kinds[item.kind].toLocaleLowerCase("en-AU") ? undefined : kinds[item.kind]} source={item.source} showSource={false} metadata={<>{details.fields.find((field) => field.label === "Reported by")?.value ?? item.source}{details.status ? ` · ${details.status}` : ""}</>}
    badgePlacement="metadata" badge={isNew || item.clinicianOnly ? <span className="inline-flex flex-wrap gap-2">{isNew ? <Badge tone="warning">Updated</Badge> : null}{item.clinicianOnly ? <Badge tone="warning">Clinician only</Badge> : null}</span> : undefined}
    sourceLabel="Record details" sourceDetails={details.fields.length ? <LabelValueList>{details.fields.map((field) => <LabelValue key={field.label} label={field.label}><span className="[overflow-wrap:anywhere]">{field.value}</span></LabelValue>)}</LabelValueList> : undefined}>
    {item.detail ? <RecordNarrative text={item.detail} label={`${item.title}, ${displayDate(item.date)}`} /> : null}
  </RecordTimelineEntry>;
}
