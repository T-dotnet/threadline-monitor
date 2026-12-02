import { act, fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { initialDemoState } from "../src/data/fixtures";
import { SettingsPage } from "../src/app/SettingsPage";
import { homeLocation, locationHref, readLocation, settingsSections, useAppNavigation } from "../src/app/app-navigation";

const hook: any = { updateOwnProfile: vi.fn(), setNotificationPreferences: vi.fn() };
vi.mock("../src/app/use-demo", () => ({ useDemo: () => hook }));
vi.mock("../src/lib/supabase", () => ({ supabase: null }));

function RoutedSettings() {
  const { location, navigate } = useAppNavigation();
  return <SettingsPage section={location.settingsSection ?? "account"} policyKey={location.policyKey} initialEvidenceKey={location.explanationKey} onSectionChange={(settingsSection, policyKey) => navigate({ ...homeLocation, page: "settings", settingsSection, policyKey })} />;
}

beforeEach(() => {
  window.history.replaceState(null, "", "/#/settings");
  hook.state = structuredClone(initialDemoState);
  hook.user = { ...initialDemoState.users[0], role: "clinician" };
  hook.updateOwnProfile.mockReset();
  hook.setNotificationPreferences.mockReset();
});

describe("Settings information architecture", () => {
  it("shows one task at a time with grouped navigation and a matching active destination", () => {
    render(<RoutedSettings />);
    expect(screen.getByRole("heading", { level: 1, name: "Profile" })).toBeVisible();
    expect(screen.getByRole("navigation", { name: "Account settings" })).toBeInTheDocument();
    expect(screen.getByRole("navigation", { name: "Help and resources" })).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "Profile" })).toHaveAttribute("aria-current", "page");
    expect(screen.queryByRole("heading", { name: "Delivery contacts" })).not.toBeInTheDocument();
    expect(screen.queryByRole("heading", { name: "Sessions and access" })).not.toBeInTheDocument();
    fireEvent.click(screen.getByRole("link", { name: "Notifications" }));
    expect(window.location.hash).toBe("#/settings/notifications");
    expect(screen.getByRole("heading", { level: 1, name: "Notifications" })).toHaveFocus();
    expect(screen.getByRole("heading", { name: "Reminder preferences" })).toBeVisible();
    expect(screen.getByRole("heading", { name: "Delivery contacts" })).toBeVisible();
    expect(screen.queryByRole("heading", { name: "Personal details" })).not.toBeInTheDocument();
    expect(screen.getByRole("link", { name: "Notifications" })).toHaveAttribute("aria-current", "page");
  });

  it("keeps client permissions in the client record and retains the menu on reference pages", async () => {
    render(<RoutedSettings />);
    fireEvent.click(screen.getByRole("link", { name: "Privacy and security" }));
    expect(screen.getByRole("link", { name: "Open clients" })).toHaveAttribute("href", "#/clients");
    expect(screen.queryByText("Connect another product")).not.toBeInTheDocument();
    fireEvent.click(screen.getByRole("link", { name: "Evidence Library" }));
    expect(window.location.hash).toBe("#/settings/evidence");
    expect(screen.getByRole("tab", { name: "Contextual guides" })).toHaveAttribute("aria-selected", "true");
    expect(screen.getByRole("navigation", { name: "Account settings" })).toBeVisible();
    act(() => window.history.back());
    await waitFor(() => expect(screen.getByRole("heading", { level: 1, name: "Privacy and security" })).toBeVisible());
    expect(window.location.hash).toBe("#/settings/security");
    fireEvent.click(screen.getByRole("link", { name: "Legal and policies" }));
    fireEvent.click(screen.getByRole("button", { name: "Privacy policy" }));
    expect(window.location.hash).toBe("#/settings/legal/privacy_notice");
    expect(screen.getAllByRole("heading", { name: "Threadline Monitor privacy policy" })).toHaveLength(1);
    expect(screen.getByRole("link", { name: "Legal and policies" })).toHaveAttribute("aria-current", "page");
    expect(screen.getAllByRole("main")).toHaveLength(1);
    fireEvent.click(screen.getByRole("button", { name: "Back to legal and policies" }));
    expect(window.location.hash).toBe("#/settings/legal");
    expect(screen.getByRole("button", { name: "Privacy policy" })).toBeVisible();
    act(() => window.history.back());
    await waitFor(() => expect(screen.getByRole("heading", { name: "Threadline Monitor privacy policy" })).toBeVisible());
  });

  it("preserves unfinished profile, notification and support inputs when switching destinations", () => {
    render(<RoutedSettings />);
    fireEvent.click(screen.getByRole("button", { name: "Edit profile" }));
    fireEvent.change(screen.getByLabelText("Full name"), { target: { value: "Synthetic reviewer" } });
    fireEvent.click(screen.getByRole("link", { name: "Notifications" }));
    fireEvent.change(screen.getByLabelText("Time zone"), { target: { value: "Australia/Adelaide" } });
    fireEvent.click(screen.getByRole("link", { name: "Help and support" }));
    fireEvent.change(screen.getByLabelText("Brief subject"), { target: { value: "Synthetic support draft" } });
    fireEvent.click(screen.getByRole("link", { name: "Profile" }));
    expect(screen.getByLabelText("Full name")).toHaveValue("Synthetic reviewer");
    fireEvent.click(screen.getByRole("link", { name: "Notifications" }));
    expect(screen.getByLabelText("Time zone")).toHaveValue("Australia/Adelaide");
    fireEvent.click(screen.getByRole("link", { name: "Help and support" }));
    expect(screen.getByLabelText("Brief subject")).toHaveValue("Synthetic support draft");
    expect(hook.updateOwnProfile).not.toHaveBeenCalled();
    expect(hook.setNotificationPreferences).not.toHaveBeenCalled();
  });

  it("saves reminder preferences from their destination and clears old feedback on navigation", async () => {
    render(<RoutedSettings />);
    fireEvent.change(screen.getByLabelText("Settings section"), { target: { value: "notifications" } });
    fireEvent.change(screen.getByLabelText("Time zone"), { target: { value: "Australia/Adelaide" } });
    fireEvent.click(screen.getByRole("button", { name: "Save notification preferences" }));
    expect(await screen.findByRole("status")).toHaveTextContent("Notification preferences saved.");
    expect(hook.setNotificationPreferences).toHaveBeenCalledWith(expect.objectContaining({ timezone: "Australia/Adelaide" }));
    fireEvent.click(screen.getByRole("link", { name: "Profile" }));
    expect(screen.queryByRole("status")).not.toBeInTheDocument();
  });

  it("retains profile input and uses error feedback when a save fails", async () => {
    hook.updateOwnProfile.mockRejectedValueOnce(new Error("Synthetic save failure"));
    render(<SettingsPage />);
    fireEvent.click(screen.getByRole("button", { name: "Edit profile" }));
    fireEvent.change(screen.getByLabelText("Full name"), { target: { value: "Synthetic reviewer" } });
    fireEvent.click(screen.getByRole("button", { name: "Save profile" }));
    expect(await screen.findByRole("alert")).toHaveTextContent("Synthetic save failure");
    expect(screen.getByLabelText("Full name")).toHaveValue("Synthetic reviewer");
    expect(screen.queryByRole("status")).not.toBeInTheDocument();
  });

  it("offers connected products to families and keeps practice controls out of their menu", () => {
    hook.user = { ...initialDemoState.users.find((user) => user.role === "family") };
    render(<SettingsPage />);
    const menu = screen.getByRole("navigation", { name: "Account settings" });
    expect(within(menu).queryByRole("link", { name: "Practice" })).not.toBeInTheDocument();
    fireEvent.click(within(menu).getByRole("link", { name: "Connected products" }));
    expect(screen.getByRole("heading", { level: 1, name: "Connected products" })).toBeVisible();
    expect(screen.queryByRole("button", { name: "Create practice" })).not.toBeInTheDocument();
  });

  it("opens notification deep links and restores destinations with browser Back and Forward", async () => {
    window.history.replaceState(null, "", "/#/settings/notifications");
    render(<RoutedSettings />);
    expect(screen.getByRole("heading", { level: 1, name: "Notifications" })).toBeVisible();
    fireEvent.click(screen.getByRole("link", { name: "Practice" }));
    expect(screen.getByRole("heading", { name: "Practice membership" })).toBeVisible();
    act(() => window.history.back());
    await waitFor(() => expect(screen.getByRole("link", { name: "Notifications" })).toHaveAttribute("aria-current", "page"));
    act(() => window.history.forward());
    await waitFor(() => expect(screen.getByRole("heading", { level: 1, name: "Practice" })).toBeVisible());
  });

  it("round-trips every section URL and retains legacy reference links", () => {
    for (const settingsSection of settingsSections) {
      const location = { ...homeLocation, page: "settings" as const, settingsSection };
      expect(readLocation(locationHref(location))).toEqual(location);
    }
    expect(readLocation("#/settings?explanation=storybook-layout")).toMatchObject({ settingsSection: "evidence", explanationKey: "storybook-layout" });
    expect(readLocation("#/settings/legal/privacy_notice")).toMatchObject({ settingsSection: "legal", policyKey: "privacy_notice" });
    expect(readLocation("#/settings/unknown")).toMatchObject({ settingsSection: "account" });
  });
});
