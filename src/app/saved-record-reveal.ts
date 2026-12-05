import { useEffect } from "react";
import type { DemoState } from "../domain/model";
import type { CareEntry } from "./CareWorkspace";
import type { CareSection } from "./app-navigation";

type Collection = "medicationEvents" | "interventionEvents" | "careActivityRecords" | "clinicalInformationRecords" | "physicalHealthMeasurements" | "tolerabilityObservations" | "clinicalReviews" | "sleepObservations" | "sleepDiaryEntries" | "childStructuredContributions" | "personalisedGoals" | "everydayObservations";
export type SavedRecordTarget = { patientId: string; panel: "care" | "goals" | "story"; section: CareSection; recordId: string };
export type RecordSaveSnapshot = Omit<SavedRecordTarget, "recordId"> & { collection: Collection; ids: Set<string>; goalId?: string; prefix?: string };

export function snapshotRecordSave(state: DemoState, patientId: string, entry: CareEntry | { type: "observation" }): RecordSaveSnapshot | null {
  let collection: Collection, section: CareSection = "records", panel: SavedRecordTarget["panel"] = "care", goalId: string | undefined, prefix: string | undefined;
  if (entry.type === "record") {
    const destinations: Partial<Record<typeof entry.kind, [Collection, CareSection]>> = {
      medication: ["medicationEvents", "treatment"], intervention: ["interventionEvents", "interventions"], care_activity: ["careActivityRecords", "interventions"], clinical: ["clinicalInformationRecords", "clinical"], physical: ["physicalHealthMeasurements", "physical"], tolerability: ["tolerabilityObservations", "tolerability"], review_marker: ["clinicalReviews", "interventions"],
    };
    const destination = destinations[entry.kind]; if (!destination) return null;
    [collection, section] = destination;
  } else if (entry.type === "participation") {
    if (entry.kind === "sleep") { collection = "sleepObservations"; section = "sleep"; }
    else if (entry.kind === "sleep_diary") { collection = "sleepDiaryEntries"; section = "sleep"; }
    else if (entry.kind === "child_contribution") { collection = "childStructuredContributions"; section = "child"; }
    else return null;
  } else if (entry.type === "goal") { collection = "personalisedGoals"; panel = "goals"; goalId = entry.goalId; }
  else if (entry.type === "observation") { collection = "everydayObservations"; panel = "story"; prefix = "observation-"; }
  else return null;
  return { patientId, panel, section, collection, goalId, prefix, ids: new Set((state[collection] ?? []).filter((item) => item.patientId === patientId).map((item) => item.id)) };
}

export function savedRecordTarget(state: DemoState, snapshot: RecordSaveSnapshot): SavedRecordTarget | null {
  const rows = (state[snapshot.collection] ?? []).filter((item) => item.patientId === snapshot.patientId);
  const added = rows.filter((item) => !snapshot.ids.has(item.id));
  // Do not guess when a refresh contains multiple new records from another writer.
  const id = snapshot.goalId && rows.some((item) => item.id === snapshot.goalId) ? snapshot.goalId : added.length === 1 ? added[0].id : null;
  return id ? { patientId: snapshot.patientId, panel: snapshot.panel, section: snapshot.section, recordId: `${snapshot.prefix ?? ""}${id}` } : null;
}

export function useRevealSavedRecord(recordId?: string, attribute = "data-record-id") {
  useEffect(() => {
    if (!recordId) return;
    const timer = window.setTimeout(() => {
      const record = Array.from(document.querySelectorAll<HTMLElement>(`[${attribute}]`)).find((item) => item.getAttribute(attribute) === recordId);
      if (!record) return;
      for (let parent: HTMLElement | null = record; parent; parent = parent.parentElement) if (parent instanceof HTMLDetailsElement) parent.open = true;
      record.dataset.savedRecord = "true";
      record.tabIndex = -1;
      record.scrollIntoView?.({ block: "center" });
      record.focus({ preventScroll: true });
    }, 0);
    return () => window.clearTimeout(timer);
  }, [recordId, attribute]);
}
