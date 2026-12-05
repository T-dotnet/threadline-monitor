import type { Meta, StoryObj } from "@storybook/react-vite";
import { useState } from "react";
import { RecordGroup, RecordGroupingToggle } from "../ui/record-grouping";
import { RecordFilterField, RecordListControls, RecordSearchField } from "../ui/record-list-controls";

function GroupedRecords() {
  const [grouped, setGrouped] = useState(false);
  const [query, setQuery] = useState("");
  return <div className="min-w-0">
    <RecordListControls layout="grouped">
      <RecordFilterField label="Browse story contributions" value="all" onChange={() => {}} options={[{ value: "all", label: "All contributions" }]} />
      <RecordSearchField label="Search contributions" placeholder="Search type, title, detail or source" value={query} onChange={setQuery} />
      <RecordGroupingToggle label="Group by contribution type" checked={grouped} onChange={setGrouped} />
    </RecordListControls>
    {grouped ? <RecordGroup label="Observation" count={1}><p className="py-4 text-sm">An example contribution retains its original detail.</p></RecordGroup> : <p className="py-4 text-sm">An example contribution retains its original detail.</p>}
  </div>;
}
const meta = { title: "Patterns/Record grouping", component: GroupedRecords } satisfies Meta<typeof GroupedRecords>;
export default meta;
type Story = StoryObj<typeof meta>;
export const ResponsiveControls: Story = {};
