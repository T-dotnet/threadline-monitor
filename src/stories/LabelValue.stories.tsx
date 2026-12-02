import type { Meta, StoryObj } from "@storybook/react-vite";
import { LabelValue } from "../ui/label-value";

const meta = {
  title: "Components/Label and value",
  component: LabelValue,
  tags: ["autodocs"],
  args: { label: "Latest update", children: "3 mornings" },
  decorators: [(Story) => <div className="max-w-xl"><Story /></div>],
  render: (args) => <dl><LabelValue {...args} /></dl>,
} satisfies Meta<typeof LabelValue>;
export default meta;
type Story = StoryObj<typeof meta>;

export const Default: Story = {};
export const Date: Story = { args: { label: "Recorded", children: <time dateTime="2026-12-01">1 Dec 2026</time> } };
export const Note: Story = { args: { label: "Note", children: "A synthetic note with enough context to wrap naturally on a narrow screen.\nA second line stays part of the same recorded value." } };
export const Zero: Story = { args: { label: "Latest update", children: 0 } };
export const GoalUpdate: Story = { render: () => <dl className="flex flex-wrap gap-x-6 gap-y-4">
  <LabelValue label="Latest update">3 mornings</LabelValue>
  <LabelValue label="Recorded"><time dateTime="2026-12-01">1 Dec 2026</time></LabelValue>
  <LabelValue label="Note" className="basis-full">Synthetic example showing a numeric goal update with its accompanying note.</LabelValue>
</dl> };
