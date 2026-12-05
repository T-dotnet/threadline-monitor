import { useEffect, useRef, useState } from "react";
import type { DemoState } from "../domain/model";
import { clinicianRecordActivity, recordActivitySources, type RecordActivitySources, type RecordActivityStatus } from "../domain/record-activity";
import { Badge } from "../ui/badge";
import type { RecordSection } from "./app-navigation";

type SeenActivity = { story: Set<string>; evidence: Set<string> };
type ViewedSection = { scope: string | null; section: RecordSection; sources: RecordActivitySources };
// Only record identities are kept, in this browser session's memory. No record
// contents, clinical acknowledgements or persistent browser storage are written.
const seenByViewer = new Map<string, SeenActivity>();

function remember(view: ViewedSection): boolean {
  if (!view.scope || (view.section !== "story" && view.section !== "evidence")) return false;
  const seen = seenByViewer.get(view.scope) ?? { story: new Set<string>(), evidence: new Set<string>() };
  let changed = false;
  for (const id of view.sources[view.section]) {
    if (!seen[view.section].has(id)) { seen[view.section].add(id); changed = true; }
  }
  seenByViewer.set(view.scope, seen);
  return changed;
}

export function useClinicianRecordActivity(state: DemoState, patientId: string, viewerId: string | null, section: RecordSection) {
  const scope = viewerId ? JSON.stringify([viewerId, patientId]) : null;
  const sources = viewerId ? recordActivitySources(state, patientId) : { story: [], evidence: [] };
  const seen = scope ? seenByViewer.get(scope) : undefined;
  const previous = useRef<ViewedSection | null>(null);
  const mounted = useRef(false);
  const [, refresh] = useState(0);
  useEffect(() => {
    const view = previous.current;
    if (view && (view.scope !== scope || view.section !== section) && remember(view)) refresh((value) => value + 1);
    previous.current = { scope, section, sources };
  });
  useEffect(() => {
    mounted.current = true;
    return () => {
      mounted.current = false;
      const view = previous.current;
      // React's development remount must not mark an unopened view as read.
      queueMicrotask(() => { if (!mounted.current && view) remember(view); });
    };
  }, []);
  const newStoryIds = new Set(viewerId ? sources.story.filter((id) => !seen?.story.has(id)) : []);
  const activity = viewerId ? clinicianRecordActivity(state, patientId, {
    story: newStoryIds.size,
    evidence: sources.evidence.filter((id) => !seen?.evidence.has(id)).length,
  }) : { story: [], evidence: [], reports: [], care: [] };
  return { ...activity, newStoryIds };

}

export function RecordActivityBadges({ items, compact = false }: { items: readonly RecordActivityStatus[]; compact?: boolean }) {
  if (!items.length) return null;
  return <span className={`inline-flex min-w-0 flex-wrap items-center ${compact ? "gap-1.5" : "gap-2"}`} aria-hidden={compact || undefined}>
    {items.map((item) => <Badge key={item.key} tone={item.tone} title={item.description} className={compact ? "min-w-5 justify-center px-1.5 py-0 text-xs leading-5 tabular-nums" : undefined}>{compact ? item.count > 99 ? "99+" : item.count : item.label}</Badge>)}
  </span>;
}
