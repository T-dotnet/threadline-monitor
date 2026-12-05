import { RecordHeading } from "./record-timeline";
import { Badge } from "./badge";
import { useState, type ReactNode } from "react";
import { ToggleLeft, ToggleRight } from "lucide-react";
import { Button } from "./button";
import { Disclosure } from "./disclosure";

// Display preferences contain no patient information and remain local to this browser.
export function useRememberedGrouping(view: "care" | "story") {
  const key = `threadline.clinician.grouping.${view}`;
  const [checked, setChecked] = useState(() => {
    try { const saved = window.localStorage.getItem(key); return saved === "true" || (saved !== "false" && view === "care"); } catch { return view === "care"; }
  });
  function update(next: boolean) {
    setChecked(next);
    try { window.localStorage.setItem(key, String(next)); } catch { /* Grouping still works when storage is unavailable. */ }
  }
  return [checked, update] as const;
}

export function RecordGroupingToggle({ label, checked, onChange }: { label: string; checked: boolean; onChange(checked: boolean): void }) {
  return <div className="col-span-full flex min-h-11 max-w-full items-center justify-self-start @min-[48rem]:col-span-1 @min-[48rem]:justify-self-end @min-[48rem]:border-l @min-[48rem]:border-divider @min-[48rem]:pl-4">
    <Button variant="ghost" className="pl-0 @min-[48rem]:pl-4" role="switch" aria-checked={checked} onClick={() => onChange(!checked)}>
      {label}
      {checked ? <ToggleRight className="size-6 text-primary" aria-hidden="true" /> : <ToggleLeft className="size-6 text-text-secondary" aria-hidden="true" />}
    </Button>
  </div>;
}

export function RecordGroup({ label, count, children, updated = false }: { label: string; count: number; children: ReactNode; updated?: boolean }) {
  const [open, setOpen] = useState(false);
  return <Disclosure className="last:border-b" open={open} onToggle={(event) => setOpen(event.currentTarget.open)}>
    <RecordDisclosureSummary label={label} count={count} badges={updated ? <Badge tone="warning">Updated</Badge> : undefined} />
    {children}
  </Disclosure>;
}

export function RecordDisclosureSummary({ label, count, badges }: { label: string; count?: number; badges?: ReactNode }) {
  return <summary><span className="flex min-w-0 flex-1 flex-wrap items-center justify-between gap-3 pr-3"><span className="min-w-0 break-words"><RecordHeading variant="domain" className="inline" data-record-disclosure-title="">{label}</RecordHeading>{count !== undefined ? <span className="ml-2 text-sm font-normal text-text-secondary">({count})</span> : null}</span>{badges ? <span className="ml-auto flex min-w-0 flex-wrap items-center gap-2">{badges}</span> : null}</span></summary>;
}
