import { fireEvent, render, screen, within } from "@testing-library/react";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { initialDemoState } from "../src/data/fixtures";
import type { DemoState, ReviewInstance, ReviewReport } from "../src/domain/model";
import { ReviewsPanel } from "../src/app/ReviewsPanel";
import { ThreadlinePatientWorkspace } from "../src/app/ThreadlinePatientWorkspace";

let state: DemoState;
let user: { id: string; role: string; displayName: string };
vi.mock("../src/app/use-demo", () => ({ useDemo: () => ({
  state, user, store: { patientForUser: (value: DemoState, id: string) => value.patients.find((item) => item.id === id) },
}) }));

const patientId = "patient-priya";
function review(id: string, date: string, status: ReviewInstance["status"] = "approved"): ReviewInstance {
  return { id, patientId, reviewerId: "clinician-maya", reviewType: "continuing_care", status,
    configurationKey: "test-review", configurationVersion: 1, scheduledOn: date, startedAt: `${date}T00:00:00Z`,
    approvedAt: status === "approved" ? `${date}T01:00:00Z` : null, previousReviewId: null, preparationSnapshot: {}, createdAt: `${date}T00:00:00Z` };
}
function report(id: string, reviewId: string, date: string, audience: "clinician" | "family" = "clinician"): ReviewReport {
  return { id, reviewId, patientId, audience, version: 1, status: "approved", title: audience === "clinician" ? "Clinical review report" : "Family review summary",
    documentType: audience === "clinician" ? "clinical_review" : "family_summary", templateKey: "test", templateVersion: 1,
    content: { summary: "The approved review summary.", carePlan: { agreedActions: "The actions saved at this review.", nextReviewDate: "2026-12-07" } },
    sourceSnapshot: {}, generationProvenance: {}, reviewerId: "clinician-maya", authorId: "clinician-maya", approvedBy: "clinician-maya",
    evidenceSnapshot: [], approvedAt: `${date}T01:00:00Z`, supersedesId: null, revokedAt: null, revocationReason: "",
    sharingStatus: "withheld", sharedAt: null, sharedBy: null, createdAt: `${date}T01:00:00Z` };
}

beforeEach(() => {
  state = structuredClone(initialDemoState);
  user = { id: "clinician-maya", role: "clinician", displayName: "Dr Maya Chen" };
});

describe("Reviews task and history", () => {
  it("offers Start review and hides previous reviews when the history is empty", () => {
    const onOpenReview = vi.fn();
    render(<ReviewsPanel patientId={patientId} onOpenReview={onOpenReview} />);
    fireEvent.click(screen.getByRole("button", { name: "Start review" }));
    expect(onOpenReview).toHaveBeenCalledOnce();
    expect(screen.getByRole("heading", { name: "Current review" })).toBeVisible();
    expect(screen.queryByRole("region", { name: "Previous reviews" })).not.toBeInTheDocument();
    expect(screen.queryByText("Completed reviews and their reports will appear here.")).not.toBeInTheDocument();
  });

  it("resumes the unfinished review even when a newer closed review exists", () => {
    state.reviewInstances = [review("draft", "2026-11-27", "in_progress"), review("closed", "2026-11-28")];
    const onOpenReview = vi.fn();
    render(<ReviewsPanel patientId={patientId} onOpenReview={onOpenReview} />);
    const current = screen.getByRole("region", { name: "Current review" });
    expect(within(current).getByText(/Started 27 Nov 2026/)).toBeVisible();
    expect(within(current).queryByText(/saved notes/)).not.toBeInTheDocument();
    fireEvent.click(within(current).getByRole("button", { name: "Resume review" }));
    expect(onOpenReview).toHaveBeenCalledOnce();
  });

  it("groups reports by review date and reads agreed actions from the approved snapshot", () => {
    state.reviewInstances = [review("older", "2026-10-30"), review("recent", "2026-11-28")];
    state.reviewReports = [report("older-clinical", "older", "2026-10-30"), report("recent-clinical", "recent", "2026-11-28"), report("recent-family", "recent", "2026-11-28", "family")];
    state.reviewSections = [{ id: "changed", reviewId: "recent", patientId, sectionKey: "actions", status: "in_progress", content: { actions: "Unapproved later edit" }, sourceReferences: [], statusReason: "", updatedAt: "2026-12-02" }];
    render(<ReviewsPanel patientId={patientId} onOpenReview={vi.fn()} />);
    const history = screen.getByRole("region", { name: "Previous reviews" });
    const rows = within(within(history).getByRole("list", { name: "Previous reviews" })).getAllByRole("listitem");
    expect(rows.map((row) => row.querySelector("time")?.textContent)).toEqual(["28 Nov 2026", "30 Oct 2026"]);
    expect(within(history).getAllByRole("heading", { level: 3 }).map((heading) => heading.textContent)).toEqual(["Continuing care", "Continuing care"]);
    expect(within(rows[0]).getByText("2 reports")).toBeVisible();
    expect(within(rows[0]).getByText("Approved")).toBeVisible();
    const recent = rows[0];
    fireEvent.click(within(recent).getByRole("button", { name: /^Review details/ }));
    expect(within(recent).getByText("The actions saved at this review.")).toBeVisible();
    expect(screen.queryByText("Unapproved later edit")).not.toBeInTheDocument();
    expect(within(recent).getAllByRole("button", { name: "PDF" })).toHaveLength(2);
  });

  it("retains report-only history and excludes another patient's records", () => {
    state.reviewInstances = [{ ...review("other", "2026-11-30"), patientId: "another-patient" }];
    state.reviewReports = [report("legacy", "legacy-review", "2026-11-28"), { ...report("private", "other", "2026-11-30"), patientId: "another-patient" }];
    render(<ReviewsPanel patientId={patientId} onOpenReview={vi.fn()} />);
    const history = screen.getByRole("region", { name: "Previous reviews" });
    expect(within(history).getByRole("heading", { name: "Clinical review" })).toBeVisible();
    expect(within(history).getByText("28 Nov 2026")).toBeVisible();
    expect(within(history).queryByText("30 Nov 2026")).not.toBeInTheDocument();
  });

  it("keeps family users out of clinician tasks and report summaries", () => {
    user = { id: "family-asha", role: "family", displayName: "Asha" };
    state.reviewReports = [report("clinical", "review", "2026-11-28"), report("family", "review", "2026-11-28", "family")];
    render(<ReviewsPanel patientId={patientId} onOpenReview={vi.fn()} />);
    expect(screen.queryByRole("button", { name: /Start review|Resume review/ })).not.toBeInTheDocument();
    expect(screen.queryByText("Clinical review report")).not.toBeInTheDocument();
    expect(screen.getByText("Family review summary")).toBeVisible();
  });

  it("hides the header review action across every client tab", () => {
    state.reviewInstances = [review("current", "2026-12-02", "in_progress")];
    const { container } = render(<ThreadlinePatientWorkspace patientId={patientId} onBack={vi.fn()} />);
    const header = container.querySelector<HTMLElement>("main > header")!;
    for (const tab of ["Overview", "Story", "Care", "Evidence", "Reviews", "Sharing"]) {
      fireEvent.click(within(header).getByRole("link", { name: tab }));
      expect(within(header).queryByRole("button", { name: "Resume review" })).not.toBeInTheDocument();
      expect(within(header).getByRole("button", { name: "Add care record" })).toBeVisible();
      expect(within(header).getByRole("button", { name: "Care setup" })).toBeVisible();
    }
  });

  it("opens the real review workflow from the tab and returns to the same Reviews view", () => {
    render(<ThreadlinePatientWorkspace patientId={patientId} onBack={vi.fn()} />);
    fireEvent.click(screen.getByRole("link", { name: "Reviews" }));
    expect(screen.getAllByRole("button", { name: "Start review" })).toHaveLength(1);
    fireEvent.click(screen.getByRole("button", { name: "Start review" }));
    expect(screen.getByRole("heading", { name: "Start Priya's next review" })).toBeVisible();
    fireEvent.click(screen.getByRole("button", { name: "Back to Reviews" }));
    expect(screen.getByRole("region", { name: "Current review" })).toBeVisible();
    expect(screen.getByRole("link", { name: "Reviews" })).toHaveAttribute("aria-current", "page");
  });

  it("keeps a single Resume review action in the current review section", () => {
    state.reviewInstances = [review("current", "2026-12-02", "in_progress")];
    render(<ThreadlinePatientWorkspace patientId={patientId} onBack={vi.fn()} />);
    fireEvent.click(screen.getByRole("link", { name: "Reviews" }));
    expect(screen.getAllByRole("button", { name: "Resume review" })).toHaveLength(1);
    expect(within(screen.getByRole("region", { name: "Current review" })).getAllByRole("button", { name: "Resume review" })).toHaveLength(1);
  });
});
