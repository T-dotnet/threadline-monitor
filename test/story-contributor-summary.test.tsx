import { fireEvent, render, screen, within } from "@testing-library/react";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { CurrentStoryChapter } from "../src/app/StoryRecord";
import { initialDemoState } from "../src/data/fixtures";
import type { DemoState, MeasurementResult } from "../src/domain/model";

let state: DemoState;
const patientId = "story-contributor-child";
vi.mock("../src/app/use-demo", () => ({ useDemo: () => ({ state }) }));

function result(id: string, raterKey: string): MeasurementResult {
  return {
    id, patientId, sessionId: `session-${id}`, instrumentKey: "interface_fixture", instrumentVersion: "1",
    informant: "parent", observedOn: "2026-12-01", scoringKey: "interface_fixture", scoringVersion: "1",
    values: { interface_value: 0 }, answeredCounts: { interface_value: 1 }, calculationProvenance: {},
    sourceKind: "collected", raterKey, raterLabel: raterKey === "contributor-a" ? "Caregiver A" : "Caregiver B",
  };
}

beforeEach(() => {
  state = structuredClone(initialDemoState);
  state.patients = [{ ...state.patients[0], id: patientId, createdAt: "2026-11-28T00:00:00Z" }];
});

describe("Story chapter heading", () => {
  it("keeps contribution filtering available without a contributor count or dialog trigger", () => {
    state.measurementResults = [result("first", "contributor-a"), result("repeat", "contributor-a"), result("second", "contributor-b")];
    render(<CurrentStoryChapter patientId={patientId} />);
    const chapter = screen.getByRole("region", { name: "Current chapter" });
    expect(within(chapter).queryByRole("button", { name: /contributors?/i })).not.toBeInTheDocument();
    expect(screen.getByRole("status")).toHaveTextContent("Showing 3 of 3 contributions");
    fireEvent.change(screen.getByRole("searchbox", { name: "Search contributions" }), { target: { value: "no matching entry" } });
    expect(screen.getByRole("status")).toHaveTextContent("Showing 0 of 3 contributions");
    expect(screen.queryByRole("dialog")).not.toBeInTheDocument();
  });
});
