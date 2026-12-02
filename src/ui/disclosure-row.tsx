import { ChevronDown } from "lucide-react";
import { useId, useState, type ReactNode } from "react";
import { cn } from "./utils";

export function DisclosureRow({ label, summary, children, defaultOpen = false, className }: { label: string; summary: string; children: ReactNode; defaultOpen?: boolean; className?: string }) {
  const [open, setOpen] = useState(defaultOpen);
  const panelId = useId();
  return <div className={cn("border-b border-divider last:border-0", className)}>
    <button type="button" className="flex min-h-[52px] w-full items-center justify-between gap-4 py-3 text-left" aria-expanded={open} aria-controls={open ? panelId : undefined} onClick={() => setOpen((current) => !current)}>
      <span><span className="block font-semibold text-heading">{label}</span><span className="mt-1 block text-sm text-text-secondary">{summary}</span></span>
      <ChevronDown className={cn("h-5 w-5 shrink-0 text-text-secondary transition-transform", open && "rotate-180")} aria-hidden="true" />
    </button>
    {open ? <div id={panelId} className="pb-5">{children}</div> : null}
  </div>;
}

