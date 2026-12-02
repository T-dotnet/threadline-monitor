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
  it("reads back an everyday observation with its own date, informant and correction context", () => {
    state.everydayObservations = [{ id: "observation", patientId, observationDate: "2026-12-02", category: "school", observation: "Synthetic observation saved through Record", informant: "parent", version: 2, supersedesId: "earlier-observation", correctionReason: "Updated synthetic wording", sourceKind: "family_entry", sourceRecordKey: "observation-reference" }, { id: "another-child", patientId: "another-child", observationDate: "2026-12-02", category: "everyday", observation: "Another child's observation", informant: "parent", sourceKind: "family_entry" }];
    render(<CareEventHistory patientId={patientId} />);
    expect(screen.getByText("Synthetic observation saved through Record")).toBeInTheDocument();
    expect(screen.getByText("Reported by Parent")).toBeInTheDocument();
    expect(screen.getByText("Version 2")).toBeInTheDocument();
    expect(screen.getByText(/Correction of an earlier observation.*Updated synthetic wording/)).toBeInTheDocument();
    expect(screen.queryByText("Another child's observation")).not.toBeInTheDocument();
    const record = within(screen.getByRole("list", { name: "Care records" })).getByRole("listitem");
    expect(record.querySelector("time")).toHaveAttribute("dateTime", "2026-12-02");
    expect(within(record).getByText("Source: Family entry")).toBeVisible();
    expect(within(record).getByText("Record reference: observation-reference")).toBeVisible();
    expect(within(record).queryByRole("button", { name: /Source details/ })).not.toBeInTheDocument();
  });
  it("preserves numeric goal values and notes alongside dated status changes", () => {
    state.personalisedGoals = [{ id: "goal", patientId, title: "Morning routine", measurementType: "numeric", unit: "mornings" }];
    state.goalProgress = [{ id: "progress", patientId, goalId: "goal", observedOn: "2026-12-01", value: { kind: "numeric", value: 3 }, note: "Synthetic context for this value", sourceKind: "family_entry", sourceRecordKey: "progress" }];
    state.goalStatusEvents = [{ id: "status", patientId, goalId: "goal", createdAt: "2026-12-02T01:00:00Z", fromStatus: "active", toStatus: "paused", reason: "Paused for now", actorId: "clinician" }];
    render(<CareEventHistory patientId={patientId} />);
    expect(screen.getByText("3 mornings")).toBeInTheDocument();
    expect(screen.getByText("Synthetic context for this value")).toBeInTheDocument();
    expect(screen.getByText("Active to Paused")).toBeInTheDocument();
    const entries = within(screen.getByRole("list", { name: "Care records" })).getAllByRole("listitem").filter((entry) => entry.querySelector("time"));
    expect(entries).toHaveLength(2);
    expect(entries[0]).toHaveTextContent("Paused for now");
    expect(entries[0].querySelector("time")).toHaveAttribute("dateTime", "2026-12-02T01:00:00Z");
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
});
