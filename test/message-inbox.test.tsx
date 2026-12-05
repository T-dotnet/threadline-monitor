import { fireEvent, render, screen, within } from "@testing-library/react";
import { expect, it, vi } from "vitest";
import { initialDemoState } from "../src/data/fixtures";
import { clinicianMessageInbox } from "../src/domain/message-inbox";
import { ClinicianMessages } from "../src/app/ClinicianMessages";
import { homeLocation, locationHref, readLocation } from "../src/app/app-navigation";

const hook = vi.hoisted(() => ({ current: null as any }));
vi.mock("../src/app/use-demo", () => ({ useDemo: () => hook.current }));
function fixture() {
  const state = structuredClone(initialDemoState);
  state.patients = ["Anika", "Noah", "Hidden client"].map((givenName, index) => ({ ...state.patients[0], id: String(index), givenName }));
  state.careCommunicationThreads = state.patients.map((patient) => ({ id: `thread-${patient.id}`, patientId: patient.id, subject: `Message ${patient.id}`, communicationType: "care_coordination", status: "open", createdBy: "family", closedBy: null, closedAt: null, createdAt: "2026-12-01T01:00:00Z", updatedAt: "2026-12-02T01:00:00Z" }));
  state.careCommunicationEntries = state.patients.map((patient) => ({ id: `entry-${patient.id}`, threadId: `thread-${patient.id}`, patientId: patient.id, authorId: patient.id === "1" ? "viewer" : "family", authorRole: patient.id === "1" ? "clinician" : "family", body: `Body ${patient.id}`, createdAt: "2026-12-02T01:00:00Z" }));
  state.messageReadReceipts = [];
  return state;
}
it("aggregates only authorised clients and treats incoming messages after the latest viewer receipt as unread", () => {
  const state = fixture(), patients = state.patients.slice(0, 2);
  let items = clinicianMessageInbox(state, "viewer", patients);
  expect(items.map((item) => item.patient.givenName)).toEqual(["Anika", "Noah"]);
  expect(items.map((item) => item.unread)).toEqual([true, false]);
  state.messageReadReceipts = [
    { id: "old", threadId: "thread-0", userId: "viewer", readThroughAt: "2026-12-01T01:00:00Z" },
    { id: "other", threadId: "thread-0", userId: "someone-else", readThroughAt: "2026-12-04T01:00:00Z" },
    { id: "latest", threadId: "thread-0", userId: "viewer", readThroughAt: "2026-12-02T01:00:00Z" },
  ].map((receipt) => ({ ...receipt, patientId: "0", createdAt: receipt.readThroughAt, updatedAt: receipt.readThroughAt }));
  expect(clinicianMessageInbox(state, "viewer", patients)[0].unread).toBe(false);
  state.careCommunicationEntries.push({ ...state.careCommunicationEntries[0], id: "new", createdAt: "2026-12-03T01:00:00Z" });
  expect(clinicianMessageInbox(state, "viewer", patients)[0].unread).toBe(true);
});
it("renders client names and unread state globally, scopes local messages, and protects new-message recipients", () => {
  const state = fixture();
  hook.current = { state, user: { id: "viewer", role: "clinician" }, store: { accessiblePatients: () => state.patients.slice(0, 2) }, markCareCommunicationRead: vi.fn().mockResolvedValue(undefined) };
  const view = render(<ClinicianMessages />);
  expect(screen.getByText("Anika")).toBeVisible(); expect(screen.getByText("Noah")).toBeVisible();
  expect(screen.queryByText("Hidden client")).not.toBeInTheDocument();
  expect(screen.getByText("Unread")).toBeVisible();
  fireEvent.click(screen.getByRole("button", { name: "Open conversation: Message 0" }));
  const dialog = screen.getByRole("dialog");
  expect(within(dialog).getByText("Body 0")).toBeVisible();
  fireEvent.click(within(dialog).getByRole("button", { name: "Mark as read" }));
  expect(hook.current.markCareCommunicationRead).toHaveBeenCalledWith("thread-0");
  view.unmount();
  const local = render(<ClinicianMessages patientId="1" />);
  expect(screen.getByText("Message 1")).toBeVisible(); expect(screen.queryByText("Message 0")).not.toBeInTheDocument();
  local.unmount(); render(<ClinicianMessages />);
  fireEvent.click(screen.getByRole("button", { name: "New message" }));
  expect(screen.getByRole("button", { name: "Continue" })).toBeDisabled();
  expect(screen.getAllByRole("option").map((option) => option.textContent)).toEqual(["Choose a client", "Anika", "Noah"]);
});
it("keeps global and client Messages routes distinct", () => {
  expect(readLocation("#/messages")).toEqual({ ...homeLocation, page: "messages" });
  expect(locationHref({ ...homeLocation, page: "messages" })).toBe("#/messages");
  expect(readLocation("#/clients/0/messages")).toMatchObject({ page: "patients", patientId: "0", panel: "messages" });
});
