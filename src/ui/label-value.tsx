import type { ReactNode } from "react";
import { RecordText } from "./record-timeline";
import { cn } from "./utils";

/** A read-only label and value, grouped inside a parent definition list. */
export function LabelValue({ label, children, className }: { label: string; children: ReactNode; className?: string }) {
  return <div data-ui="label-value" className={cn("flex min-w-0 flex-col gap-1", className)}>
    <dt className="text-xs font-normal leading-[1.5] text-text-secondary">{label}</dt>
    <dd className="min-w-0"><RecordText>{children}</RecordText></dd>
  </div>;
}
