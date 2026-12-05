import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { ClinicianWorkspaceShell } from "../src/app/ClinicianWorkspaceShell";
import { homeLocation } from "../src/app/app-navigation";
import { initialDemoState } from "../src/data/fixtures";

const patients = [
  { ...initialDemoState.patients[0], id: "client-a", givenName: "Anika", age: 10 },
  { ...initialDemoState.patients[0], id: "client-b", givenName: "Noah", age: 9 },
];
vi.mock("../src/app/use-demo", () => ({ useDemo: () => ({
  user: initialDemoState.users[0], state: { ...initialDemoState, patients: [...patients, { ...patients[0], id: "not-accessible", givenName: "Hidden child" }] },
  store: { accessiblePatients: () => patients }, signOut: vi.fn(),
}) }));

describe("clinician client selector", () => {
  it("shows the current child's name and age and switches records without carrying an open dialog", () => {
    const navigate = vi.fn();
    render(<ClinicianWorkspaceShell page="patients" onNavigate={vi.fn()} location={{ ...homeLocation, page: "patients", patientId: "client-a", panel: "evidence", evidenceSection: "requests", reviewOpen: true }} onLocationChange={navigate}><main /></ClinicianWorkspaceShell>);
    expect(screen.getByRole("combobox", { name: "Switch client" })).toHaveValue("client-a");
    expect(screen.getByText("Age 10")).toBeInTheDocument();
    expect(screen.queryByRole("option", { name: "Hidden child" })).not.toBeInTheDocument();
    fireEvent.change(screen.getByRole("combobox", { name: "Switch client" }), { target: { value: "client-b" } });
    expect(navigate).toHaveBeenCalledWith({ ...homeLocation, page: "patients", patientId: "client-b", panel: "evidence" });
  });

  it("offers a client choice on global pages without implying that the first record is selected", () => {
    const navigate = vi.fn();
    render(<ClinicianWorkspaceShell page="home" onNavigate={vi.fn()} location={homeLocation} onLocationChange={navigate}><main /></ClinicianWorkspaceShell>);
    expect(screen.getByRole("combobox", { name: "Switch client" })).toHaveValue("");
    expect(screen.queryByText("Age 10")).not.toBeInTheDocument();
    fireEvent.change(screen.getByRole("combobox", { name: "Switch client" }), { target: { value: "client-b" } });
    expect(navigate).toHaveBeenCalledWith({ ...homeLocation, page: "patients", patientId: "client-b", panel: "overview" });
  });
});
