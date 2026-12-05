import { fireEvent, render, screen, within } from "@testing-library/react";
import { expect, it, vi } from "vitest";
import { initialDemoState } from "../src/data/fixtures";
import { CareEventHistory } from "../src/app/CareEventHistory";

const hook = vi.hoisted(() => ({ state: null as any }));
vi.mock("../src/app/use-demo", () => ({ useDemo: () => hook }));

it("keeps Updated on a collapsed Care group only while matching records contain current-chapter activity", () => {
  const patientId = "grouped-update-check";
  hook.state = structuredClone(initialDemoState);
  hook.state.patients = [{ ...hook.state.patients[0], id: patientId }];
  hook.state.clinicalReviews = [{ id: "review", patientId, reviewedOn: "2026-11-28", summary: "Synthetic review" }];
  hook.state.clinicalInformationRecords = [
    { id: "current", observedOn: "2026-12-02", title: "Current record" },
    { id: "earlier", observedOn: "2026-11-20", title: "Earlier record" },
  ].map((item) => ({ ...item, patientId, recordType: "school_performance", status: "reported", detail: "Synthetic layout record", setting: "school", structuredData: {}, clinicianId: "test", sourceKind: "test", sourceRecordKey: item.id, createdAt: item.observedOn }));
  render(<CareEventHistory patientId={patientId} topic="clinical" />);
  expect(screen.getByRole("switch", { name: "Group by care record" })).toHaveAttribute("aria-checked", "true");
  const summary = screen.getByRole("heading", { name: "Clinical information", level: 3 }).closest("summary")!;
  expect(within(summary).getByText("Updated", { exact: true })).toBeVisible();
  fireEvent.click(summary);
  expect(screen.getAllByText("Updated", { exact: true })).toHaveLength(2);
  fireEvent.change(screen.getByLabelText("Search records"), { target: { value: "Earlier record" } });
  expect(screen.queryByText("Updated", { exact: true })).not.toBeInTheDocument();
});
