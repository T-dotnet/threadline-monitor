import type { Meta, StoryObj } from "@storybook/react-vite";
import { RecordHeading as MasterHeading, RecordMetadata as MasterMetadata, RecordText as MasterText, RecordTimeline as MasterTimeline, RecordTimelineEntry as MasterEntry } from "../ui/record-timeline";
import { Badge } from "../ui/badge";
import { Button } from "../ui/button";

const meta = { title: "Components/Record timeline", tags: ["autodocs"], decorators: [(Story) => <div className="mx-auto max-w-3xl"><Story /></div>] } satisfies Meta;
export default meta;
type Story = StoryObj<typeof meta>;
export const RecordTimeline: Story = { render: () => <MasterTimeline label="Synthetic dated records"><MasterEntry title="Family observation" date="2026-12-02" kind="Everyday observation" metadata="Reported by Parent" source="Synthetic Storybook fixture" sourceRecordKey="preview-observation"><p>Synthetic layout text for a dated record with source details.</p></MasterEntry><MasterEntry title="Review preparation" date="2026-12-01" kind="In progress" kindTone="info" source="Synthetic Storybook fixture"><p>Rows share dividers and preserve dates and source information.</p></MasterEntry></MasterTimeline> };
export const RecordTimelineEntry: Story = { render: () => <MasterTimeline label="Single synthetic record"><MasterEntry title="A long record title that wraps naturally at narrow viewport widths" date="2026-12-02" kind="Care record" metadata="Synthetic context" source="Synthetic Storybook fixture" sourceRecordKey="preview-record-001" actions={<Button variant="secondary">View record</Button>}><p>Context stays beside the dated record and remains readable on mobile.</p></MasterEntry></MasterTimeline> };
export const RecordHeading: Story = { render: () => <MasterHeading>A clear record title</MasterHeading> };
export const RecordMetadata: Story = { render: () => <MasterMetadata><Badge tone="info">Clinical information</Badge><span aria-hidden="true">·</span><span>Synthetic context</span></MasterMetadata> };
export const RecordText: Story = { render: () => <MasterText>A synthetic observation uses the same regular body text as labelled data values.</MasterText> };
export const QuestionnaireRequests: Story = { render: () => <MasterTimeline label="Synthetic request rows" variant="request"><MasterEntry title="Existing request layout" date="2026-12-10" dateLabel="Due" kind="Questionnaire" source="Synthetic Storybook fixture" informant="parent" badge={<Badge tone="warning">Pending</Badge>} variant="request" sourceLabel="Request details" sourceDetails={<p>Additional synthetic request information.</p>} inlineDisclosure actions={<Button variant="secondary">View request</Button>} /></MasterTimeline> };
export const MissingDate: Story = { render: () => <MasterTimeline label="Record with unavailable date"><MasterEntry title="Undated source record" date={null} source="Synthetic Storybook fixture" inlineDisclosure /></MasterTimeline> };
