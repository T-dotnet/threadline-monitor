import { useState } from "react";
import { fireEvent, render, screen, within } from "@testing-library/react";
import { expect, it } from "vitest";
import { RecordFilterField, RecordListControls, RecordSearchField } from "../src/ui/record-list-controls";
import { RecordGroupingToggle } from "../src/ui/record-grouping";

function Harness() {
  const [query, setQuery] = useState(""), [type, setType] = useState("all"), [group, setGroup] = useState(false);
  return <><RecordListControls filterTitle="Filter care records"><RecordFilterField label="Type" value={type} onChange={setType} options={[{ value: "all", label: "All" }, { value: "clinical", label: "Clinical" }]} /><RecordSearchField label="Search records" placeholder="Search" value={query} onChange={setQuery} /><RecordGroupingToggle label="Group by type" checked={group} onChange={setGroup} /></RecordListControls><output>{query}|{type}|{String(group)}</output></>;
}
it("keeps search outside and stages contextual filters until Apply; Cancel and Escape discard changes", () => {
  render(<Harness />);
  fireEvent.change(screen.getByLabelText("Search records"), { target: { value: "school" } });
  expect(screen.getByRole("status")).toHaveTextContent("school|all|false");
  expect(screen.queryByLabelText("Type")).not.toBeInTheDocument();
  fireEvent.click(screen.getByRole("switch"));
  const trigger = screen.getByRole("button", { name: "Filters" });
  fireEvent.click(trigger);
  let dialog = screen.getByRole("dialog", { name: "Filter care records" });
  fireEvent.change(within(dialog).getByLabelText("Type"), { target: { value: "clinical" } });
  expect(within(dialog).queryByRole("switch")).not.toBeInTheDocument();
  expect(screen.getByRole("status")).toHaveTextContent("school|all|true");
  fireEvent.click(within(dialog).getByRole("button", { name: "Cancel" }));
  expect(screen.getByRole("status")).toHaveTextContent("school|all|true");
  fireEvent.click(trigger); dialog = screen.getByRole("dialog");
  expect(within(dialog).getByLabelText("Type")).toHaveValue("all");
  fireEvent.change(within(dialog).getByLabelText("Type"), { target: { value: "clinical" } });

  fireEvent.click(within(dialog).getByRole("button", { name: "Apply filters" }));
  expect(screen.getByRole("status")).toHaveTextContent("school|clinical|true");
  expect(screen.getByRole("button", { name: "Filters, 1 active" })).toHaveFocus();
  fireEvent.click(screen.getByRole("button", { name: "Filters, 1 active" }));
  fireEvent.click(screen.getByRole("button", { name: "Reset filters" }));
  fireEvent.keyDown(document, { key: "Escape" });
  expect(screen.getByRole("status")).toHaveTextContent("school|clinical|true");
  fireEvent.click(screen.getByRole("button", { name: "Filters, 1 active" }));
  fireEvent.click(screen.getByRole("button", { name: "Reset filters" }));
  fireEvent.click(screen.getByRole("button", { name: "Apply filters" }));
  expect(screen.getByRole("status")).toHaveTextContent("school|all|true");
});
