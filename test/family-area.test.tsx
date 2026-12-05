import { fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { beforeEach, describe, expect, it, vi } from "vitest";
import App from "../src/App";
import { initialDemoState } from "../src/data/fixtures";
import { FamilySharedSummaries, FamilyStoryView } from "../src/app/FamilyStoryView";
import { CareCommunication } from "../src/app/FamilyClinicianPanels";
import { FamilyQuestionnairesView } from "../src/app/FamilyQuestionnairesView";
import { StrictMode } from "react";
import { interimSwanDefinition } from "../src/data/instruments/swan";
import { homeLocation, locationHref, readLocation } from "../src/app/app-navigation";

let hook: any;
vi.mock("../src/app/use-demo", () => ({ useDemo: () => hook }));
vi.mock("../src/lib/feature-flags", () => ({ featureFlags: { threadChapters: true } }));
vi.mock("../src/lib/supabase", () => ({ supabase: null }));

beforeEach(() => {
  window.history.replaceState(null, "", "/#/family/patient-priya/overview");
  const state = structuredClone(initialDemoState);
  hook = {
    state, user: { ...state.users.find((item) => item.role === "family"), status: "active" }, loading: false,
    store: { accessiblePatients: () => state.patients, patientForUser: (_: unknown, id: string) => state.patients.find((item) => item.id === id) },
    markCareCommunicationRead: vi.fn().mockResolvedValue(undefined),
    recordObservation: vi.fn().mockResolvedValue(undefined), recordStrength: vi.fn().mockResolvedValue(undefined),
  };
});

function report(id: string, additions: object = {}) {
  return { id, patientId: "patient-priya", audience: "family", status: "approved", sharingStatus: "shared", revokedAt: null, title: `Summary ${id}`, version: 1, sharedAt: "2026-12-02T00:00:00Z", createdAt: "2026-12-01T00:00:00Z", content: { familyNarrative: `Shared narrative ${id}` }, ...additions };
}

describe("Family area continuity", () => {
  it("keeps an unfinished note across real family routes and identifies each active destination", async () => {
    render(<App />);
    fireEvent.click(await screen.findByRole("button", { name: "Add a note" }));
    fireEvent.change(await screen.findByLabelText("What did you notice?"), { target: { value: "Keep my unfinished family note" } });
    const navigation = within(screen.getByRole("navigation", { name: "Family views" }));
    fireEvent.click(navigation.getByRole("link", { name: "Story" }));
    expect(await screen.findByRole("heading", { name: "Current chapter" })).toBeVisible();
    expect(navigation.getByRole("link", { name: "Story" })).toHaveAttribute("aria-current", "page");
    fireEvent.click(navigation.getByRole("link", { name: "Questionnaires" }));
    expect(await screen.findByRole("heading", { name: "Your questionnaires" })).toBeVisible();
    fireEvent.click(navigation.getByRole("link", { name: /Sharing/ }));
    expect(await screen.findByRole("heading", { name: "Messages" })).toBeVisible();
    expect(screen.getByLabelText("What did you notice?")).toHaveValue("Keep my unfinished family note");
    expect(screen.queryByRole("link", { name: "Clients" })).not.toBeInTheDocument();
  });

  it("round trips all family sharing sections and preserves request identity", () => {
    for (const sharingSection of ["messages", "resources", "connections", "permissions"] as const) {
      const location = { ...homeLocation, patientId: "family child / 1", family: true, panel: "sharing" as const, sharingSection };
      expect(readLocation(locationHref(location))).toMatchObject(location);
    }
    const location = { ...homeLocation, patientId: "patient-priya", family: true, panel: "evidence" as const, requestId: "family request / 2" };
    expect(readLocation(locationHref(location))).toMatchObject(location);
  });

  it("opens the approved shared narrative from the overview instead of an unrelated story destination", async () => {
    hook.state.reviewReports = [report("shared")];
    render(<App />);
    fireEvent.click(await screen.findByRole("button", { name: "Open shared summary" }));
    await waitFor(() => expect(screen.getByText("Shared narrative shared")).toBeVisible());
    expect(screen.getByRole("button", { name: "Download summary PDF" })).toBeVisible();
    expect(window.location.hash).toBe("#/family/patient-priya/story");
  });
});

describe("Family content boundaries", () => {
  it("includes only current approved summaries explicitly shared with this family", () => {
    hook.state.reviewReports = [
      report("shared"), report("withheld", { sharingStatus: "withheld" }), report("draft", { status: "draft" }),
      report("revoked", { revokedAt: "2026-12-02T01:00:00Z" }), report("clinician", { audience: "clinician" }),
      report("another-child", { patientId: "other-child" }), report("old"), report("new", { supersedesId: "old" }),
    ];
    render(<FamilySharedSummaries patientId="patient-priya" openId="shared" />);
    expect(screen.getByText("Shared narrative shared")).toBeVisible();
    expect(screen.getByText("Summary new")).toBeVisible();
    for (const id of ["withheld", "draft", "revoked", "clinician", "another-child", "old"]) expect(screen.queryByText(`Shared narrative ${id}`)).not.toBeInTheDocument();
  });

  it("searches the family chapter without exposing another child or clinician-only contributions", () => {
    hook.state.clinicalReviews = [];
    hook.state.everydayObservations = [
      { id: "family-note", patientId: "patient-priya", observationDate: "2026-12-02", observation: "Family morning update", category: "everyday", informant: "parent" },
      { id: "other-note", patientId: "another-child", observationDate: "2026-12-02", observation: "Another child's private update", category: "everyday", informant: "parent" },
    ];
    hook.state.childStructuredContributions = [{ id: "confidential", patientId: "patient-priya", observedOn: "2026-12-02", responseValue: "Confidential clinician view" }];
    render(<FamilyStoryView patientId="patient-priya" summaryId={null} onAddNote={vi.fn()} />);
    expect(screen.getByText("Family morning update")).toBeVisible();
    expect(screen.queryByText("Another child's private update")).not.toBeInTheDocument();
    expect(screen.queryByText("Confidential clinician view")).not.toBeInTheDocument();
    fireEvent.change(screen.getByRole("searchbox", { name: "Search contributions" }), { target: { value: "No matching phrase" } });
    expect(screen.getByRole("heading", { name: "No matching contributions" })).toBeVisible();
    fireEvent.click(screen.getAllByRole("button", { name: "Clear filters" })[0]);
    expect(screen.getByText("Family morning update")).toBeVisible();
  });

  it("opens a message before marking it read and preserves the unread state when the request fails", async () => {
    hook.state.careCommunicationThreads = [{ id: "family-thread", patientId: "patient-priya", subject: "Question for your family", communicationType: "information_request", status: "open" }];
    hook.state.careCommunicationEntries = [{ id: "received", threadId: "family-thread", authorId: "clinician", authorRole: "clinician", body: "Read this original message", createdAt: "2026-12-02T00:00:00Z" }];
    hook.state.messageReadReceipts = [];
    hook.markCareCommunicationRead.mockRejectedValueOnce(new Error("Synthetic failure"));
    render(<CareCommunication patientId="patient-priya" showReadState />);
    expect(screen.getByText("Read this original message")).not.toBeVisible();
    fireEvent.click(screen.getByText("Question for your family"));
    expect(screen.getByText("Read this original message")).toBeVisible();
    expect(hook.markCareCommunicationRead).not.toHaveBeenCalled();
    fireEvent.click(screen.getByRole("button", { name: "Mark as read" }));
    expect(await screen.findByRole("alert")).toHaveTextContent("could not be marked as read");
    expect(screen.getByText("Unread")).toBeVisible();
    fireEvent.click(screen.getByRole("button", { name: "Mark as read" }));
    await waitFor(() => expect(hook.markCareCommunicationRead).toHaveBeenCalledTimes(2));
  });
});

describe("Family questionnaires", () => {
  it("shows parent questionnaires without the removed results section and keeps background information on request", () => {
    const request = hook.state.measurementRequests.find((item: any) => item.respondent === "parent");
    const open = vi.fn();
    render(<FamilyQuestionnairesView patientId="patient-priya" onOpenRequest={open} onShowAll={vi.fn()} />);
    const queue = within(screen.getByRole("list", { name: "Questionnaires to complete" }));
    expect(queue.getByRole("heading", { name: request.displayName })).toBeVisible();
    expect(queue.queryByText("Teacher")).not.toBeInTheDocument();
    expect(screen.queryByRole("heading", { name: "Measurements" })).not.toBeInTheDocument();
    expect(screen.queryByText("Previous questionnaires and results")).not.toBeInTheDocument();
    expect(screen.getByText("About these questionnaires").closest("details")).not.toHaveAttribute("open");
    fireEvent.click(queue.getByRole("button", { name: `Start ${request.displayName}` }));
    expect(open).toHaveBeenCalledExactlyOnceWith(request.id);
  });

  it("shows Continue only for this parent's draft and retains its saved response count", () => {
    const request = hook.state.measurementRequests.find((item: any) => item.respondent === "parent");
    hook.state.measurementSessions = [{ id: "another-parent", patientId: "patient-priya", requestId: request.id, contributorId: "someone-else", status: "in_progress", responses: [{ itemKey: "other-answer" }] }];
    const view = render(<FamilyQuestionnairesView patientId="patient-priya" onOpenRequest={vi.fn()} onShowAll={vi.fn()} />);
    expect(screen.queryByRole("button", { name: `Continue ${request.displayName}` })).not.toBeInTheDocument();
    hook.state.measurementSessions[0].contributorId = hook.user.id;
    view.rerender(<FamilyQuestionnairesView patientId="patient-priya" onOpenRequest={vi.fn()} onShowAll={vi.fn()} />);
    expect(screen.getByRole("button", { name: `Continue ${request.displayName}` })).toBeVisible();
    expect(screen.getByText("1 response saved. Continue where you left off.")).toBeVisible();
  });

  it("opens the selected form in one step, avoids a duplicate start, and returns to the list on save and close", async () => {
    const request = hook.state.measurementRequests.find((item: any) => item.respondent === "parent");
    request.instrumentKey = interimSwanDefinition.key;
    request.instrumentVersion = interimSwanDefinition.version;
    request.instrumentDefinitionId = "existing-synthetic-definition";
    hook.state.instrumentDefinitions = [{ id: request.instrumentDefinitionId, key: interimSwanDefinition.key, version: interimSwanDefinition.version, definition: interimSwanDefinition }];
    const close = vi.fn();
    hook.state.measurementSessions = [];
    hook.startMeasurementSession = vi.fn().mockImplementation(async () => {
      hook.state.measurementSessions.push({ id: "new-parent-draft", patientId: "patient-priya", requestId: request.id, contributorId: hook.user.id, instrumentKey: request.instrumentKey, instrumentVersion: request.instrumentVersion, status: "in_progress", responses: [], savedAt: "2026-12-02T00:00:00Z", informant: "parent", context: {}, assistance: {} });
      return "new-parent-draft";
    });
    render(<StrictMode><FamilyQuestionnairesView patientId="patient-priya" requestId={request.id} onOpenRequest={vi.fn()} onShowAll={close} /></StrictMode>);
    expect(await screen.findByRole("button", { name: "Save and close" })).toBeVisible();
    expect(hook.startMeasurementSession).toHaveBeenCalledExactlyOnceWith("patient-priya", request.id, "parent", {});
    fireEvent.click(screen.getByRole("button", { name: "Save and close" }));
    expect(close).toHaveBeenCalledOnce();
    expect(hook.startMeasurementSession).toHaveBeenCalledOnce();
  });
});
