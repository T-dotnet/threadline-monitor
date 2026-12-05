import { describe, expect, it } from "vitest";
import { initialDemoState } from "../src/data/fixtures";
import { savedRecordTarget, snapshotRecordSave } from "../src/app/saved-record-reveal";
import type { CareEntry } from "../src/app/CareWorkspace";

describe("saved record destinations", () => {
  const cases = [
    ["medication", "medicationEvents", "treatment"], ["intervention", "interventionEvents", "interventions"], ["care_activity", "careActivityRecords", "interventions"], ["clinical", "clinicalInformationRecords", "clinical"], ["physical", "physicalHealthMeasurements", "physical"], ["tolerability", "tolerabilityObservations", "tolerability"], ["review_marker", "clinicalReviews", "interventions"],
  ] as const;
  it.each(cases)("reveals a newly saved %s record regardless of its date", (kind, collection, section) => {
    const state = structuredClone(initialDemoState);
    const snapshot = snapshotRecordSave(state, "qa-patient", { type: "record", kind })!;
    expect(savedRecordTarget(state, snapshot)).toBeNull();
    ((state[collection] ??= []) as any[]).push({ id: "other", patientId: "other-patient", observedOn: "2026-12-06" }, { id: "saved-id", patientId: "qa-patient", observedOn: "2020-01-01" });
    expect(savedRecordTarget(state, snapshot)).toEqual({ patientId: "qa-patient", panel: "care", section, recordId: "saved-id" });
  });
  it.each([["sleep", "sleepObservations", "sleep"], ["sleep_diary", "sleepDiaryEntries", "sleep"], ["child_contribution", "childStructuredContributions", "child"]] as const)("routes %s to its care category", (kind, collection, section) => {
    const state = structuredClone(initialDemoState), snapshot = snapshotRecordSave(state, "qa-patient", { type: "participation", kind })!;
    ((state[collection] ??= []) as any[]).push({ id: "saved-id", patientId: "qa-patient" });
    expect(savedRecordTarget(state, snapshot)).toMatchObject({ panel: "care", section, recordId: "saved-id" });
  });
  it("routes new observations to Story and new goals to Goals", () => {
    const state = structuredClone(initialDemoState);
    const observation = snapshotRecordSave(state, "qa-patient", { type: "observation" })!, goal = snapshotRecordSave(state, "qa-patient", { type: "goal", kind: "create" })!;
    state.everydayObservations.push({ id: "note", patientId: "qa-patient" } as any);
    state.personalisedGoals.push({ id: "goal", patientId: "qa-patient" } as any);
    expect(savedRecordTarget(state, observation)).toMatchObject({ panel: "story", recordId: "observation-note" });
    expect(savedRecordTarget(state, goal)).toMatchObject({ panel: "goals", recordId: "goal" });
    const update = snapshotRecordSave(state, "qa-patient", { type: "goal", kind: "update", goalId: "goal" })!;
    expect(savedRecordTarget(state, update)).toMatchObject({ panel: "goals", recordId: "goal" });
  });
  it("keeps settings in their existing confirmation flow and never guesses between concurrent new records", () => {
    const state = structuredClone(initialDemoState);
    for (const entry of [{ type: "record", kind: "physical_schedule" }, { type: "participation", kind: "child_settings" }, { type: "plan" }] as CareEntry[]) expect(snapshotRecordSave(state, "qa-patient", entry)).toBeNull();
    const snapshot = snapshotRecordSave(state, "qa-patient", { type: "record", kind: "physical" })!;
    state.physicalHealthMeasurements.push({ id: "a", patientId: "qa-patient" } as any, { id: "b", patientId: "qa-patient" } as any);
    expect(savedRecordTarget(state, snapshot)).toBeNull();
  });
});
