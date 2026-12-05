import { fireEvent, render, screen, within } from "@testing-library/react";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { initialDemoState } from "../src/data/fixtures";
import { RecordedResultSource } from "../src/app/RecordedResultSource";
import { OverviewLatest } from "../src/app/OverviewLatest";
import { FamilyObservationForm } from "../src/app/StoryRecord";
import { sourceVersionLabel } from "../src/domain/presentation";
let hook: any;
vi.mock("../src/app/use-demo", () => ({ useDemo: () => hook }));
beforeEach(() => {
 const state = structuredClone(initialDemoState);
 const base = { patientId: state.patients[0].id, sessionId: "test-session", instrumentKey: "swan", instrumentVersion: "phenx-px121502", informant: "parent" as const, scoringKey: "swan_domain_mean", scoringVersion: "phenx-px121502-domain-mean-v1", answeredCounts: {}, calculationProvenance: {}, sourceKind: "collected" as const };
 state.measurementResults = [{ ...base, id: "private-result-earlier", observedOn: "2026-11-01", values: { inattention: 1 }, raterKey: "private-rater", raterLabel: "Caregiver A" }, { ...base, id: "private-result-latest", observedOn: "2026-12-01", values: { inattention: 0 }, raterKey: "private-rater", raterLabel: "Caregiver A" }];
 hook = { state, user: state.users.find((item) => item.role === "family"), recordObservation: vi.fn(), recordStrength: vi.fn() };
});
describe("Charter source and entry safeguards", () => {
 it("opens the exact stored result with person/date/zero intact, without internal IDs", () => {
  const result=hook.state.measurementResults[1];
  render(<RecordedResultSource patientId={result.patientId} resultId={result.id} />);
  fireEvent.click(screen.getByRole("button", { name: /View source:/ }));
  const dialog=screen.getByRole("dialog");
  expect(dialog).toHaveTextContent("Caregiver A");
  expect(dialog).toHaveTextContent("1 Dec 2026");
  expect(within(dialog).getByText("0", { exact: true })).toBeVisible();
  expect(dialog).not.toHaveTextContent("private-result");
  expect(dialog).not.toHaveTextContent("private-rater");
  fireEvent.click(within(dialog).getByRole("button", { name: "Close" }));
  expect(screen.queryByRole("dialog")).not.toBeInTheDocument();
 });
 it("labels overview comparisons and opens their original result directly", () => {
  render(<OverviewLatest patientId={hook.state.measurementResults[0].patientId} onOpenEvidence={() => undefined} />);
  expect(screen.getByText(/Caregiver A/)).toBeVisible();
  fireEvent.click(screen.getByRole("button", { name: /Latest source:/ }));
  expect(screen.getByRole("dialog")).toHaveTextContent("1 Dec 2026");
 });
 it("states note audience and provides help inside the protected composer", () => {
  const rendered = render(<FamilyObservationForm patientId={hook.state.patients[0].id} childName="Priya" open />);
  const dialog=rendered.container;
  expect(dialog).toHaveTextContent("Your family and any connected care team can read this note");
  expect(dialog).toHaveTextContent("not continuously monitored");
  fireEvent.click(within(dialog).getByText("Help and safety"));
  expect(within(dialog).getByRole("link", { name: "call 000 in an emergency" })).toHaveAttribute("href", "tel:000");
 });
 it("keeps exact source editions readable without changing recorded keys", () => {
  expect(sourceVersionLabel("phenx-px121502")).toBe("PhenX Toolkit protocol 121502");
  expect(sourceVersionLabel("phenx-px121502-domain-mean-v1")).toBe("Domain mean, version 1");
 });
});
