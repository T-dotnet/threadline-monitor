import type { DemoState } from "./model";
import { localCalendarDate } from "./calendar-date";
import { pendingCareSetupItems } from "./care-setup";
import { outstandingCheckInWorkload } from "./check-in-burden";
import { currentChapterStart, storyDevelopments } from "./story";
import { authoritativeNextReviewDate, duePhysicalChecks } from "./thread-chapters";

export interface RecordActivityStatus {
  key: string;
  count: number;
  label: string;
  description: string;
  tone: "info" | "success" | "warning";
}
export interface RecordActivitySources { story: string[]; evidence: string[] }
export type RecordActivitySections = Record<"story" | "evidence" | "reports" | "care", RecordActivityStatus[]>;

/** New activity uses the same chapter boundary as the visible Story. */
export function recordActivitySources(state: DemoState, patientId: string): RecordActivitySources {
  const since = currentChapterStart(state, patientId);
  return {
    story: storyDevelopments(state, patientId, "clinician")
      .filter((item) => item.date >= since && item.kind !== "review").map((item) => item.id),
    evidence: state.measurementRequests
      .filter((item) => item.patientId === patientId && item.status === "completed" && (!item.completedAt || item.completedAt.slice(0, 10) >= since))
      .map((item) => `${item.id}:${item.completedAt ?? "completed"}`),
  };
}

export function clinicianRecordActivity(state: DemoState, patientId: string, unseen: { story: number; evidence: number }, today = localCalendarDate()): RecordActivitySections {
  const activity: RecordActivitySections = { story: [], evidence: [], reports: [], care: [] };
  if (unseen.story) activity.story.push({ key: "new_stories", count: unseen.story, label: `${unseen.story} new`, description: `${unseen.story} new story contribution${unseen.story === 1 ? "" : "s"}`, tone: "warning" });
  if (unseen.evidence) activity.evidence.push({ key: "new_completed", count: unseen.evidence, label: `${unseen.evidence} newly completed`, description: `${unseen.evidence} newly completed questionnaire${unseen.evidence === 1 ? "" : "s"}`, tone: "success" });
  const outstanding = outstandingCheckInWorkload(state, patientId).openRequests.length;
  if (outstanding) activity.evidence.push({ key: "outstanding", count: outstanding, label: `${outstanding} outstanding`, description: `${outstanding} outstanding questionnaire${outstanding === 1 ? "" : "s"}`, tone: "warning" });

  const open = state.reviewInstances.filter((item) => item.patientId === patientId && !["approved", "shared", "superseded", "cancelled"].includes(item.status));
  const progress = open.filter((item) => item.status !== "planned").length;
  if (progress) activity.reports.push({ key: "review_in_progress", count: progress, label: `${progress} in progress`, description: `${progress} review${progress === 1 ? "" : "s"} in progress`, tone: "info" });
  const planned = open.filter((item) => item.status === "planned");
  const due = planned.filter((item) => item.scheduledOn && item.scheduledOn <= today).length;
  const upcoming = planned.length - due;
  if (due) activity.reports.push({ key: "review_due", count: due, label: `${due} due`, description: `${due} planned review${due === 1 ? "" : "s"} due`, tone: "warning" });
  if (upcoming) activity.reports.push({ key: "review_upcoming", count: upcoming, label: `${upcoming} upcoming`, description: `${upcoming} upcoming review${upcoming === 1 ? "" : "s"}`, tone: "info" });
  if (!open.length) {
    const patient = state.patients.find((item) => item.id === patientId);
    const next = patient && authoritativeNextReviewDate(patient);
    if (next) activity.reports.push(next <= today
      ? { key: "review_due", count: 1, label: "Review due", description: `Review due on ${next}`, tone: "warning" }
      : { key: "review_upcoming", count: 1, label: "Upcoming", description: `Upcoming review on ${next}`, tone: "info" });
  }

  const checks = duePhysicalChecks(state, patientId, today).length;
  const setup = pendingCareSetupItems(state, patientId).length;
  if (checks) activity.care.push({ key: "checks_due", count: checks, label: `${checks} check${checks === 1 ? "" : "s"} due`, description: `${checks} physical health check${checks === 1 ? "" : "s"} due`, tone: "warning" });
  else if (setup) activity.care.push({ key: "setup_needed", count: setup, label: `${setup} setup item${setup === 1 ? "" : "s"}`, description: `${setup} care setup item${setup === 1 ? "" : "s"} to complete`, tone: "warning" });
  return activity;
}
