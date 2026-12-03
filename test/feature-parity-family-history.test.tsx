import { act, fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { beforeEach, describe, expect, it, vi } from "vitest";
import App from "../src/App";
import { FamilyQuestionnairesView } from "../src/app/FamilyQuestionnairesView";
import { initialDemoState } from "../src/data/fixtures";
import { homeLocation, locationHref, readLocation } from "../src/app/app-navigation";

let hook: any;
vi.mock("../src/app/use-demo", () => ({ useDemo: () => hook }));
vi.mock("../src/lib/feature-flags", () => ({ featureFlags: { threadChapters: true } }));
vi.mock("../src/lib/supabase", () => ({ supabase: null }));

const patientId = "patient-priya";
const definition = {
  key: "family-history-fixture", version: "1", displayName: "Saved family questionnaire",
  eligibleInformants: ["parent"], instructions: [],
  domains: [{ key: "recorded_value", label: "Saved value" }],
  items: [{ key: "saved-answer", prompt: "Original answer from this saved submission", responseType: "number", required: true, domainKey: "recorded_value" }],
  scoring: { key: "fixture_recorded", version: "1", method: "configured_aggregates", decimals: 2, outputs: [] },
};

function request(id: string, status: string, options: object = {}) {
  return { id, patientId, instrumentKey: definition.key, instrumentVersion: definition.version, instrumentDefinitionId: "history-definition", displayName: `Questionnaire ${id}`, respondent: "parent", status, requestKind: "ad_hoc", planVersionId: null, dueDate: "2026-12-10", dueLabel: "Due 10 Dec", issuedAt: "2026-12-01T00:00:00Z", completedAt: status === "completed" ? "2026-12-02T10:30:00Z" : null, ...options };
}

beforeEach(() => {
  window.history.replaceState(null, "", "/#/home");
  const state: any = structuredClone(initialDemoState);
  const family = { ...state.users.find((item: any) => item.role === "family"), status: "active" };
  state.measurementRequests = [request("open-parent", "issued"), request("completed-parent", "completed"), request("cancelled-parent", "cancelled"), request("expired-parent", "expired"), request("completed-teacher", "completed", { respondent: "teacher" }), request("other-child", "completed", { patientId: "another-child" })];
  state.instrumentDefinitions = [{ id: "history-definition", key: definition.key, version: definition.version, displayName: definition.displayName, definition }];
  state.measurementSessions = [{ id: "saved-family-session", patientId, requestId: "completed-parent", instrumentKey: definition.key, instrumentVersion: definition.version, definitionHash: "fixture-source-hash", informant: "parent", status: "submitted", contributorId: family.id, contributorLabel: "Family", context: {}, assistance: {}, startedAt: "2026-12-02T10:00:00Z", savedAt: "2026-12-02T10:30:00Z", submittedAt: "2026-12-02T10:30:00Z", responses: [{ itemKey: "saved-answer", state: "answered", rawValue: 0 }] }];
  state.measurementResults = [{ id: "saved-family-result", patientId, sessionId: "saved-family-session", instrumentKey: definition.key, instrumentVersion: definition.version, informant: "parent", observedOn: "2026-12-02", scoringKey: "fixture_recorded", scoringVersion: "1", values: { recorded_value: 0 }, answeredCounts: { recorded_value: 1 }, calculationProvenance: { missingAsZero: false }, sourceKind: "collected", raterKey: family.id, raterLabel: "Family" }, { id: "other-child-result", patientId: "another-child", sessionId: "another-session", instrumentKey: "unavailable-other-child", instrumentVersion: "1", informant: "parent", observedOn: "2026-12-03", scoringKey: "fixture_recorded", scoringVersion: "1", values: { recorded_value: 999 }, answeredCounts: { recorded_value: 1 }, calculationProvenance: {}, sourceKind: "collected", raterKey: "another-parent" }];
  hook = { state, user: family, loading: false, store: { accessiblePatients: () => state.patients, patientForUser: (_: unknown, id: string) => state.patients.find((item: any) => item.id === id) }, confirmMeasurementBaseline: vi.fn(), reviewEvidenceImportItem: vi.fn(), startMeasurementSession: vi.fn(), saveMeasurementResponse: vi.fn(), submitMeasurementSession: vi.fn() };
});

function familyView(props: object = {}) {
  return render(<FamilyQuestionnairesView patientId={patientId} onOpenRequest={vi.fn()} onShowAll={vi.fn()} {...props} />);
}

describe("Restored family questionnaire history", () => {
  it("keeps assigned tasks first and reveals previous results on request", () => {
    familyView();
    expect(screen.getByRole("tab", { name: "To complete" })).toHaveAttribute("aria-selected", "true");
    expect(screen.getByRole("button", { name: "Start Questionnaire open-parent" })).toBeInTheDocument();
    expect(screen.queryByRole("heading", { name: "Measurement history" })).not.toBeInTheDocument();
    fireEvent.click(screen.getByRole("tab", { name: "Previous results" }));
    expect(screen.getByRole("tab", { name: "Previous results" })).toHaveAttribute("aria-selected", "true");
    expect(screen.getByRole("heading", { name: "Measurement history" })).toBeInTheDocument();
    expect(screen.getByText("Previous questionnaires, results and recorded answers, with their original dates and sources.")).toBeInTheDocument();
    expect(hook.startMeasurementSession).not.toHaveBeenCalled();
  });

  it("retains completed, cancelled and expired parent requests without another child or teacher requests", () => {
    familyView({ section: "history" });
    const previous = within(screen.getByRole("region", { name: "Previous questionnaires" }));
    expect(previous.getByText("Questionnaire completed-parent")).toBeInTheDocument();
    expect(previous.getByText("Questionnaire cancelled-parent")).toBeInTheDocument();
    expect(previous.getByText("Questionnaire expired-parent")).toBeInTheDocument();
    expect(previous.queryByText("Questionnaire open-parent")).not.toBeInTheDocument();
    expect(previous.queryByText("Questionnaire completed-teacher")).not.toBeInTheDocument();
    expect(previous.queryByText("Questionnaire other-child")).not.toBeInTheDocument();
    expect(previous.getByText("Completed 2 Dec 2026")).toHaveAttribute("datetime", "2026-12-02T10:30:00Z");
    expect(previous.getAllByText("Requested for 10 Dec 2026")).toHaveLength(3);
  });

  it("reads original answers and scoring provenance, preserving a recorded zero", () => {
    familyView({ section: "history" });
    const history = within(screen.getByRole("list", { name: "Measurement history" }));
    expect(history.getByText("0.00")).toBeInTheDocument();
    expect(history.getByText(/Derived using fixture_recorded, version 1/)).toBeInTheDocument();
    expect(history.getByText("Original answer from this saved submission")).not.toBeVisible();
    fireEvent.click(history.getByText("Inspect original responses"));
    expect(history.getByText("Original answer from this saved submission")).toBeVisible();
    expect(history.getByText("0", { exact: true })).toBeVisible();
    expect(screen.queryByText("999.00")).not.toBeInTheDocument();
  });

  it("keeps clinician baseline and imported-evidence review actions out of family history", () => {
    familyView({ section: "history" });
    for (const name of ["Mark historical reference", "Establish treatment baseline", "Still relevant", "Needs updating", "Missing", "Preview package", "Authorise import"]) expect(screen.queryByRole("button", { name })).not.toBeInTheDocument();
    expect(hook.confirmMeasurementBaseline).not.toHaveBeenCalled();
    expect(hook.reviewEvidenceImportItem).not.toHaveBeenCalled();
  });

  it("supports a controlled history destination and reports selected view changes", () => {
    const onSectionChange = vi.fn();
    const view = familyView({ section: "history", onSectionChange });
    expect(screen.getByRole("tab", { name: "Previous results" })).toHaveAttribute("aria-selected", "true");
    fireEvent.click(screen.getByRole("tab", { name: "To complete" }));
    expect(onSectionChange).toHaveBeenCalledWith("requests");
    view.rerender(<FamilyQuestionnairesView patientId={patientId} section="requests" onSectionChange={onSectionChange} onOpenRequest={vi.fn()} onShowAll={vi.fn()} />);
    expect(screen.getByRole("tab", { name: "To complete" })).toHaveAttribute("aria-selected", "true");
  });

  it("resumes only the current contributor's assigned draft without starting a new session", async () => {
    const onShowAll = vi.fn();
    hook.state.measurementSessions.push({ ...hook.state.measurementSessions[0], id: "another-parents-draft", requestId: "open-parent", contributorId: "another-parent", status: "in_progress" }, { ...hook.state.measurementSessions[0], id: "my-draft", requestId: "open-parent", contributorId: hook.user.id, status: "in_progress" });
    familyView({ requestId: "open-parent", section: "history", onShowAll });
    expect(await screen.findByRole("button", { name: "Save and close" })).toBeInTheDocument();
    expect(screen.queryByRole("heading", { name: "Previous questionnaires" })).not.toBeInTheDocument();
    expect(hook.startMeasurementSession).not.toHaveBeenCalled();
    fireEvent.click(screen.getByRole("button", { name: "Save and close" }));
    expect(onShowAll).toHaveBeenCalledOnce();
  });

  it("round trips the family history URL without losing patient identity", () => {
    const history = { ...homeLocation, patientId: "family child / record", family: true, panel: "evidence" as const, evidenceSection: "history" as const };
    expect(readLocation(locationHref(history))).toMatchObject(history);
    expect(locationHref(history)).toBe("#/family/family%20child%20%2F%20record/evidence/history");
  });

  it("keeps the real family history destination through back navigation and app remount", async () => {
    const view = render(<App />);
    const navigation = within(await screen.findByRole("navigation", { name: "Family views" }));
    fireEvent.click(navigation.getByRole("link", { name: "Questionnaires" }));
    fireEvent.click(await screen.findByRole("tab", { name: "Previous results" }));
    expect(window.location.hash).toBe("#/family/patient-priya/evidence/history");
    expect(screen.getByRole("heading", { name: "Measurement history" })).toBeVisible();
    fireEvent.click(screen.getByRole("tab", { name: "To complete" }));
    expect(window.location.hash).toBe("#/family/patient-priya/evidence");
    await act(async () => {
      const back = new Promise<void>((resolve) => window.addEventListener("popstate", () => resolve(), { once: true }));
      window.history.back();
      await back;
    });
    await waitFor(() => expect(screen.getByRole("tab", { name: "Previous results" })).toHaveAttribute("aria-selected", "true"));
    view.unmount();
    render(<App />);
    expect(await screen.findByRole("heading", { name: "Measurement history" })).toBeVisible();
    expect(window.location.hash).toBe("#/family/patient-priya/evidence/history");
  });
});
