import { fireEvent, render, screen, within } from "@testing-library/react";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { initialDemoState } from "../src/data/fixtures";
import { CareEventHistory } from "../src/app/CareEventHistory";

let state: any;
const patientId = "care-history-child";
vi.mock("../src/app/use-demo", () => ({ useDemo: () => ({ state }) }));

beforeEach(() => {
  state = structuredClone(initialDemoState);
  for (const key of ["everydayObservations", "clinicalReviews", "medicationEvents", "interventionEvents", "careActivityRecords", "clinicalInformationRecords", "physicalHealthMeasurements", "tolerabilityObservations", "sleepObservations", "sleepDiaryEntries", "childStructuredContributions", "goalProgress", "goalStatusEvents", "personalisedGoals"]) state[key] = [];
});

describe("Care event history", () => {
  it("keeps observations, strengths and all goal records out of Care", () => {
    state.everydayObservations = [{ id: "observation", patientId, observationDate: "2026-12-02", category: "everyday", observation: "Story-only observation", informant: "parent", sourceKind: "family_entry" }];
    state.strengthReflections = [{ id: "strength", patientId, observedOn: "2026-12-02", category: "strength", reflection: "Story-only strength", informant: "parent" }];
    state.personalisedGoals = [{ id: "goal", patientId, title: "Goals-only title", measurementType: "numeric", unit: "mornings" }];
    state.goalProgress = [{ id: "progress", patientId, goalId: "goal", observedOn: "2026-12-01", value: { kind: "numeric", value: 3 }, note: "Goals-only update", sourceKind: "family_entry" }];
    state.goalStatusEvents = [{ id: "status", patientId, goalId: "goal", createdAt: "2026-12-02", fromStatus: "active", toStatus: "paused", reason: "Goals-only status" }];
    render(<CareEventHistory patientId={patientId} />);
    expect(screen.getByRole("heading", { name: "No care events recorded yet" })).toBeInTheDocument();
    expect(screen.queryByRole("list", { name: "Care records" })).not.toBeInTheDocument();
  });

  it("makes the latest-twelve limit explicit and searches the full record set", () => {
    state.clinicalInformationRecords = Array.from({ length: 15 }, (_, index) => ({ id: `record-${index}`, patientId, observedOn: `2026-11-${String(index + 1).padStart(2, "0")}`, recordType: "daily_functioning", status: "reported", title: `Synthetic record ${index + 1}`, detail: index === 0 ? "Find this earlier context" : "Synthetic detail", setting: "", sourceKind: "clinician_record", sourceRecordKey: `record-${index}` }));
    render(<CareEventHistory patientId={patientId} />);
    expect(screen.getByRole("status")).toHaveTextContent("Showing 12 of 15 care records");
    expect(screen.queryByRole("heading", { name: /^Synthetic record 1$/ })).not.toBeInTheDocument();
    fireEvent.change(screen.getByRole("searchbox", { name: "Search records" }), { target: { value: "earlier context" } });
    expect(screen.getByRole("heading", { name: /^Synthetic record 1$/ })).toBeInTheDocument();
    fireEvent.change(screen.getByRole("searchbox"), { target: { value: "unmatched" } });
    expect(screen.getByRole("heading", { name: "No matching care records" })).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Clear search" }));
    expect(screen.getByRole("searchbox")).toHaveFocus();
    fireEvent.click(screen.getByRole("button", { name: "Show all care records (15)" }));
    expect(screen.getByRole("status")).toHaveTextContent("Showing 15 of 15 care records");
    expect(within(screen.getByRole("list", { name: "Care records" })).getAllByRole("listitem")).toHaveLength(15);
  });

  it("groups the full record set and keeps search active when toggled", () => {
    state.clinicalInformationRecords = Array.from({ length: 15 }, (_, index) => ({ id: `record-${index}`, patientId, observedOn: `2026-11-${String(index + 1).padStart(2, "0")}`, recordType: "daily_functioning", status: "reported", title: `Synthetic record ${index + 1}`, detail: index === 0 ? "Find this earlier context" : "Synthetic detail", setting: "", sourceKind: "clinician_record", sourceRecordKey: `record-${index}` }));
    render(<CareEventHistory patientId={patientId} />);
    const toggle = screen.getByRole("switch", { name: "Group by care record" });
    expect(toggle).toHaveAttribute("aria-checked", "false");
    fireEvent.click(toggle);
    expect(toggle).toHaveAttribute("aria-checked", "true");
    expect(screen.getByRole("status")).toHaveTextContent("Showing 15 of 15 care records");
    expect(screen.getByRole("heading", { name: "Clinical information" }).closest("details")).not.toHaveAttribute("open");
    screen.getByRole("heading", { name: "Clinical information" }).closest("details")!.open = true;
    expect(within(screen.getByRole("list", { name: "Clinical information records" })).getAllByRole("listitem")).toHaveLength(15);
    fireEvent.change(screen.getByRole("searchbox"), { target: { value: "earlier context" } });
    expect(screen.getByRole("status")).toHaveTextContent("Showing 1 of 15 care records");
    expect(screen.getByRole("heading", { name: "Synthetic record 1" })).toBeInTheDocument();
    fireEvent.click(toggle);
    expect(screen.getByRole("list", { name: "Care records" })).toBeInTheDocument();
  });

  it("keeps zero values, marked corrections and missingness explicit without adding configuration events", () => {
    state.sleepDiaryEntries = [{ id: "diary", patientId, diaryDate: "2026-12-02", responseState: "answered", informant: "parent", bedtime: null, sleepOnsetTime: null, wakeTime: null, nightWakings: 0, daytimeImpact: "" }];
    state.physicalHealthMeasurements = [{ id: "physical", patientId, observedOn: "2026-12-01", heightCm: null, weightKg: 20, systolicBp: null, diastolicBp: null, heartRate: null, bmi: null, context: "", recordStatus: "entered_in_error", correctionReason: "Synthetic correction", correctedAt: "2026-12-02T02:00:00Z", sourceKind: "clinician_record", sourceRecordKey: "physical" }];
    state.tolerabilityObservations = [{ id: "missing", patientId, observedOn: "2026-12-02", symptom: "Appetite observation", responseState: "not_collected", severity: "not_known", impact: "not_known", informant: "parent", treatmentContext: "", notes: "", isBaseline: false, sourceKind: "clinician_record", sourceRecordKey: "missing" }];
    state.childParticipationProfiles = [{ id: "configuration", patientId, status: "enabled", updatedAt: "2026-12-02" }];
    render(<CareEventHistory patientId={patientId} />);
    expect(screen.getByText("Night wakings 0")).toBeInTheDocument();
    expect(screen.getByText(/Excluded from active summaries and charts/)).toBeInTheDocument();
    expect(screen.getByText(/Response: Not collected/)).toBeInTheDocument();
    expect(within(screen.getByRole("list", { name: "Care records" })).getAllByRole("listitem")).toHaveLength(3);
    expect(screen.queryByText("configuration")).not.toBeInTheDocument();
  });

  it("shows a useful empty state and tolerates missing optional collections", () => {
    delete state.clinicalInformationRecords;
    delete state.goalStatusEvents;
    render(<CareEventHistory patientId={patientId} />);
    expect(screen.getByRole("heading", { name: "No care events recorded yet" })).toBeInTheDocument();
    expect(screen.queryByRole("searchbox", { name: "Search records" })).not.toBeInTheDocument();
    expect(screen.queryByRole("status")).not.toBeInTheDocument();
  });

  it("keeps reported status and setting visible while moving secondary type and provenance into details", () => {
    state.clinicalInformationRecords = [{ id: "school", patientId, observedOn: "2026-12-02", recordType: "school_performance", status: "reported", title: "School routines update", detail: "Synthetic routines context.", setting: "School", sourceKind: "local_fixture", sourceRecordKey: "school-reference" }];
    render(<CareEventHistory patientId={patientId} />);
    const row = screen.getByRole("heading", { name: "School routines update" }).closest("li")!;
    expect(within(row).getByText("Reported · School")).toBeVisible();
    expect(within(row).queryByText("School performance")).not.toBeInTheDocument();
    expect(within(row).queryByText("Local fixture")).not.toBeInTheDocument();
    expect(within(row).queryByRole("button", { name: /Read more/ })).not.toBeInTheDocument();
    fireEvent.click(within(row).getByRole("button", { name: /Record details/ }));
    expect(within(row).getByText("School performance")).toBeVisible();
    expect(within(row).getByText("Local fixture")).toBeVisible();
    expect(within(row).getByText("school-reference")).toBeVisible();
  });

  it("uses the shared long-text reader and still searches the final paragraph", () => {
    const scroll = vi.spyOn(HTMLElement.prototype, "scrollHeight", "get").mockReturnValue(240);
    try {
      const note = "Synthetic care narrative. ".repeat(50) + "Final searchable paragraph.";
      state.clinicalInformationRecords = [{ id: "long", patientId, observedOn: "2026-12-02", recordType: "daily_functioning", status: "reported", title: "Care narrative", detail: note, sourceKind: "clinician_record" }];
      render(<CareEventHistory patientId={patientId} />);
      expect(screen.getByRole("heading", { name: "Care narrative" })).toBeVisible();
      const read = screen.getByRole("button", { name: /Read more of Care narrative/ });
      const content = document.getElementById(read.getAttribute("aria-controls")!)!;
      expect(content).toHaveClass("line-clamp-3");
      fireEvent.click(read);
      expect(content).not.toHaveClass("line-clamp-3");
      expect(content.textContent).toBe(note);
      fireEvent.change(screen.getByRole("searchbox", { name: "Search records" }), { target: { value: "Final searchable paragraph" } });
      expect(screen.getByRole("status")).toHaveTextContent("Showing 1 of 1 care records");
    } finally { scroll.mockRestore(); }
  });

});
