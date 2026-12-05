import type { Meta, StoryObj } from "@storybook/react-vite";
import { useState } from "react";
import { RecordResultsStatus } from "../ui/record-list-controls";
import { Button } from "../ui/button";

const meta = {
  title: "Components/Record results status",
  component: RecordResultsStatus,
} satisfies Meta<typeof RecordResultsStatus>;
export default meta;
type Story = StoryObj<typeof meta>;
export const AllResults: Story = { args: { children: "Showing 4 of 4 goals · In progress first" } };
export const NoResults: Story = { args: { children: "Showing 0 of 4 goals" } };
function FilteredExample() {
  const [filtered, setFiltered] = useState(true);
  return <RecordResultsStatus actions={<Button variant="ghost" onClick={() => setFiltered(!filtered)}>{filtered ? "Clear filters" : "Show in-progress goals"}</Button>}>
    {filtered ? "Showing 1 of 4 goals · In progress" : "Showing 4 of 4 goals · In progress first"}
  </RecordResultsStatus>;
}
export const WithFilterAction: Story = {
  args: { children: "Showing 1 of 4 goals · In progress" },
  render: () => <FilteredExample />,
};
