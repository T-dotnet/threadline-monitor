import { StrictMode } from "react";
import { act, fireEvent, render, renderHook, screen, within } from "@testing-library/react";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { initialDemoState } from "../src/data/fixtures";
import { clinicianRecordActivity, recordActivitySources } from "../src/domain/record-activity";
import { useClinicianRecordActivity } from "../src/app/record-activity";
import { ThreadlinePatientWorkspace } from "../src/app/ThreadlinePatientWorkspace";
import type { RecordSection } from "../src/app/app-navigation";

let hook: any;
let sequence = 0;
let patientId: string;
let state: any;
vi.mock("../src/app/use-demo", () => ({ useDemo: () => hook }));

beforeEach(() => {
  patientId = `activity-patient-${++sequence}`;
  state = structuredClone(initialDemoState);
  state.patients = [{ ...state.patients[0], id: patientId, age: 20, givenName: "Synthetic child", nextReviewDate: null, createdAt: "2026-07-01T00:00:00Z" }];
  state.measurementPlans = [{ id: "activity-plan", patientId, status: "active", currentVersion: 1, name: "Synthetic plan" }];
  state.measurementPlanVersions = [{ id: "activity-plan-version", planId: "activity-plan", version: 1, stageKey: "synthetic-stage" }];
  state.measurementRequests = [];
  state.clinicalReviews = [];
  state.reviewInstances = [];
  state.physicalHealthMeasurements = [];
  state.medicationEvents = [];
  hook = { state, user: { id: `activity-clinician-${sequence}`, role: "clinician", status: "approved" }, store: { patientForUser: (_state: any, id: string) => state.patients.find((item: any) => item.id === id) } };
});

function observation(id = "new-story", date = "2026-12-02") {
  return { id, patientId, observationDate: date, observation: "Synthetic observation", category: "everyday", informant: "parent", version: 1, sourceKind: "family_entry" };
}
function request(id: string, status: string, completedAt: string | null = null) {
  return { id, patientId, status, completedAt, displayName: "Synthetic questionnaire", instrumentKey: "synthetic", respondent: "parent", dueDate: null, dueLabel: "No due date", issuedAt: "2026-12-01T00:00:00Z" };
}
function review(status: string, scheduledOn: string | null = "2026-12-07") {
  return { id: "activity-review", patientId, status, scheduledOn, reviewerId: hook.user.id, reviewType: "continuing_care", createdAt: "2026-12-01T00:00:00Z" };
}
function activity(unseen = { story: 0, evidence: 0 }) {
  return clinicianRecordActivity(state, patientId, unseen, "2026-12-04");
}

describe("clinician record activity", () => {
  it("counts current-chapter stories and completed questionnaires, excluding earlier history and other patients", () => {
    state.clinicalReviews = [{ id: "chapter-boundary", patientId, reviewedOn: "2026-11-28" }];
    state.everydayObservations = [observation(), observation("old", "2026-11-01"), { ...observation("other"), patientId: "another-patient" }];
    state.measurementRequests = [request("completed", "completed", "2026-12-02T00:00:00Z"), request("old", "completed", "2026-11-01T00:00:00Z"), request("pending", "pending"), { ...request("other", "completed"), patientId: "another-patient" }];
    expect(recordActivitySources(state, patientId)).toEqual({ story: ["observation-new-story"], evidence: ["completed:2026-12-02T00:00:00Z"] });
  });

  it("keeps green newly completed and amber outstanding counts separate, excluding drafts and inactive requests", () => {
    state.measurementRequests = ["issued", "pending", "in_progress", "overdue", "draft", "cancelled", "expired", "completed"].map((status) => request(status, status));
    expect(activity({ story: 0, evidence: 1 }).evidence).toMatchObject([
      { count: 1, tone: "success", label: "1 newly completed" },
      { count: 4, tone: "warning", label: "4 outstanding" },
    ]);
  });

  it.each(["preparing", "in_progress", "draft_completed", "amended"])("recognises %s as an active review", (status) => {
    state.reviewInstances = [review(status)];
    expect(activity().reports).toMatchObject([{ count: 1, label: "1 in progress", tone: "info" }]);
  });

  it("separates upcoming and due planned reviews and ignores closed reviews", () => {
    state.reviewInstances = [review("planned"), { ...review("planned", "2026-12-03"), id: "due" }, { ...review("approved"), id: "closed" }, { ...review("cancelled"), id: "cancelled" }];
    expect(activity().reports).toMatchObject([{ count: 1, label: "1 due", tone: "warning" }, { count: 1, label: "1 upcoming", tone: "info" }]);
  });

  it("uses the recorded next review date only when there is no open review", () => {
    state.patients[0].nextReviewDate = "2026-12-07";
    expect(activity().reports).toMatchObject([{ count: 1, label: "Upcoming", tone: "info" }]);
    state.reviewInstances = [review("in_progress")];
    expect(activity().reports).toMatchObject([{ count: 1, label: "1 in progress", tone: "info" }]);
    state.reviewInstances = [];
    state.patients[0].nextReviewDate = "2026-12-03";
    expect(activity().reports).toMatchObject([{ count: 1, label: "Review due", tone: "warning" }]);
  });

  it("uses existing due physical checks before incomplete Care setup, never an arbitrary record count", () => {
    state.patients[0].age = 10;
    state.measurementPlanVersions = [];
    state.childParticipationProfiles = [];
    expect(activity().care).toMatchObject([{ count: 2, label: "2 setup items", tone: "warning" }]);
    state.physicalHealthMeasurements = [{ id: "old-height", patientId, observedOn: "2026-01-01", heightCm: 100, weightKg: null, systolicBp: null, diastolicBp: null, heartRate: null }];
    expect(activity().care).toMatchObject([{ count: 1, label: "1 check due", tone: "warning" }]);
  });

  it("shows no badges when there is no new or actionable activity", () => {
    expect(activity()).toEqual({ story: [], evidence: [], reports: [], care: [] });
  });
});

describe("viewing new activity", () => {
  it("clears new stories on leaving Story and detects later arrivals without changing clinical data", () => {
    state.everydayObservations = [observation()];
    const before = JSON.stringify(state);
    const view = renderHook(({ section }: { section: RecordSection }) => useClinicianRecordActivity(state, patientId, hook.user.id, section), { initialProps: { section: "overview" as RecordSection } });
    expect(view.result.current.story[0].count).toBe(1);
    expect(view.result.current.newStoryIds.has("observation-new-story")).toBe(true);
    view.rerender({ section: "story" });
    expect(view.result.current.story[0].count).toBe(1);
    view.rerender({ section: "care" });
    expect(view.result.current.story).toEqual([]);
    expect(view.result.current.newStoryIds.size).toBe(0);
    expect(JSON.stringify(state)).toBe(before);
    state.everydayObservations.push(observation("later-arrival"));
    view.rerender({ section: "care" });
    expect(view.result.current.story[0].count).toBe(1);
  });

  it("clears only the newly completed count after Evidence and retains outstanding questionnaires", () => {
    state.measurementRequests = [request("completed", "completed"), request("outstanding", "issued")];
    const view = renderHook(({ section }: { section: RecordSection }) => useClinicianRecordActivity(state, patientId, hook.user.id, section), { initialProps: { section: "evidence" as RecordSection } });
    expect(view.result.current.evidence).toHaveLength(2);
    view.rerender({ section: "overview" });
    expect(view.result.current.evidence).toMatchObject([{ key: "outstanding", count: 1, tone: "warning" }]);
  });

  it("keeps viewed activity isolated by clinician and patient", () => {
    state.everydayObservations = [observation(), { ...observation(), patientId: "another-patient" }];
    const view = renderHook(({ id, viewer, section }: { id: string; viewer: string; section: RecordSection }) => useClinicianRecordActivity(state, id, viewer, section), { initialProps: { id: patientId, viewer: hook.user.id, section: "story" as RecordSection } });
    view.rerender({ id: patientId, viewer: hook.user.id, section: "care" });
    expect(view.result.current.story).toEqual([]);
    view.rerender({ id: patientId, viewer: "different-clinician", section: "overview" });
    expect(view.result.current.story[0].count).toBe(1);
    view.rerender({ id: "another-patient", viewer: hook.user.id, section: "overview" });
    expect(view.result.current.story[0].count).toBe(1);
  });

  it("does not clear a deep-linked Story during the React development remount", async () => {
    state.everydayObservations = [observation()];
    const view = renderHook(() => useClinicianRecordActivity(state, patientId, hook.user.id, "story"), { wrapper: StrictMode });
    await act(async () => { await Promise.resolve(); });
    view.rerender();
    expect(view.result.current.story[0].count).toBe(1);
    view.unmount();
    await act(async () => { await Promise.resolve(); });
    const reopened = renderHook(() => useClinicianRecordActivity(state, patientId, hook.user.id, "overview"));
    expect(reopened.result.current.story).toEqual([]);
  });
});

it("pairs tab colours with heading labels, keeps accessible names stable, and includes status text in mobile navigation", () => {
  state.patients[0].age = 10;
  state.childParticipationProfiles = [];
  state.measurementPlanVersions = [];
  state.everydayObservations = [observation()];
  state.measurementRequests = [request("completed", "completed"), request("outstanding", "issued")];
  state.reviewInstances = [review("in_progress")];
  render(<ThreadlinePatientWorkspace patientId={patientId} onBack={vi.fn()} />);
  const navigation = screen.getByRole("navigation", { name: "Record section" });
  const story = within(navigation).getByRole("link", { name: "Story" });
  expect(story).toHaveAccessibleDescription("1 new story contribution");
  expect(story.querySelector('[data-tone="success"]')).toHaveTextContent("1");
  expect(screen.getByRole("option", { name: "Evidence · 1 outstanding" })).toBeInTheDocument();
  expect(within(navigation).getByRole("link", { name: "Evidence" }).querySelector('[data-tone="success"]')).toBeNull();
  fireEvent.click(story);
  expect(within(screen.getByRole("heading", { name: "Current chapter" }).closest("header")!).queryByText("1 new")).not.toBeInTheDocument();
  expect(screen.getByText("New", { exact: true })).toHaveAttribute("data-tone", "success");
  fireEvent.click(within(navigation).getByRole("link", { name: "Evidence" }));
  expect(within(screen.getByRole("heading", { name: "Evidence" }).closest("header")!).queryByText("1 newly completed")).not.toBeInTheDocument();
  expect(within(navigation).getByRole("link", { name: "Story" })).not.toHaveAttribute("aria-describedby");
  fireEvent.click(within(navigation).getByRole("link", { name: "Care" }));
  expect(screen.getByRole("region", { name: "Complete care setup" })).toHaveTextContent("Review the remaining settings to complete care setup.");
  expect(screen.getByRole("heading", { name: "Care history" }).parentElement?.querySelector('[data-tone="warning"]')).toBeNull();
  expect(within(navigation).getByRole("link", { name: "Evidence" })).toHaveAccessibleDescription("1 outstanding questionnaire");
  fireEvent.click(within(navigation).getByRole("link", { name: "Reviews" }));
  expect(screen.queryByText("1 in progress", { exact: true })).not.toBeInTheDocument();
});
