import { useState, type ReactNode } from "react";
import { ToggleLeft, ToggleRight } from "lucide-react";
import { Button } from "./button";
import { Disclosure } from "./disclosure";

export function RecordGroupingToggle({ label, checked, onChange }: { label: string; checked: boolean; onChange(checked: boolean): void }) {
  return <div className="col-span-full flex min-h-11 max-w-full items-center justify-self-start @min-[58rem]:col-span-1 @min-[58rem]:justify-self-end @min-[58rem]:border-l @min-[58rem]:border-divider @min-[58rem]:pl-4">
    <Button variant="ghost" className="pl-0 @min-[58rem]:pl-4" role="switch" aria-checked={checked} onClick={() => onChange(!checked)}>
      {label}
      {checked ? <ToggleRight className="size-6 text-primary" aria-hidden="true" /> : <ToggleLeft className="size-6 text-text-secondary" aria-hidden="true" />}
    </Button>
  </div>;
}

export function RecordGroup({ label, count, children }: { label: string; count: number; children: ReactNode }) {
  const [open, setOpen] = useState(false);
  return <Disclosure open={open} onToggle={(event) => setOpen(event.currentTarget.open)}>
    <summary><h3 className="inline font-sans text-base font-semibold text-heading">{label}</h3><span className="ml-2 text-sm font-normal text-text-secondary">({count})</span></summary>
    {children}
  </Disclosure>;
}
