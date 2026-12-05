import type { Meta, StoryObj } from "@storybook/react-vite";
import { RecordDisclosureSummary } from "../ui/record-grouping";
import { Disclosure } from "../ui/disclosure";
import { Badge } from "../ui/badge";

const meta = {
  title: "Components/Record disclosure summary",
  component: RecordDisclosureSummary,
  render: (args) => <Disclosure>
    <RecordDisclosureSummary {...args} />
    <p className="py-4 text-sm text-text-secondary">Synthetic record detail remains available when the summary is expanded.</p>
  </Disclosure>,
} satisfies Meta<typeof RecordDisclosureSummary>;
export default meta;
type Story = StoryObj<typeof meta>;
export const Default: Story = { args: { label: "Morning routine" } };
export const WithCount: Story = { args: { label: "Observation", count: 3 } };
export const WithBadges: Story = {
  args: { label: "Morning routine", badges: <><Badge tone="warning">Updated</Badge><Badge tone="info">In progress</Badge></> },
};
export const LongLabel: Story = {
  args: { label: "A longer synthetic record title that wraps while keeping its count and update badge available", count: 12, badges: <Badge tone="warning">Updated</Badge> },
};
