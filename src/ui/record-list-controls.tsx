import { Search, SlidersHorizontal } from "lucide-react";
import { Children, Fragment, cloneElement, isValidElement, useRef, useState, type ReactElement, type ReactNode, type Ref } from "react";
import { cn } from "./utils";
import { Input, Select } from "./input";
import { Button } from "./button";
import { Badge } from "./badge";
import { Modal } from "./modal";
import { FormActions } from "./form";

type FilterProps = { label: string; value: string; onChange(value: string): void; options: readonly { value: string; label: string }[] };
type Drafts = Record<string, string>;
function flatten(children: ReactNode): ReactNode[] {
  return Children.toArray(children).flatMap((child) => isValidElement<{ children?: ReactNode }>(child) && child.type === Fragment ? flatten(child.props.children) : [child]);
}

export function RecordListControls({ children, label, className, filterTitle = "Filters", contextual = true, showFilterSummary = true }: {
  children: ReactNode; layout?: "grouped" | "grid" | "single" | "clients" | "evidence" | "toolbar"; label?: string; className?: string; filterTitle?: string; contextual?: boolean; showFilterSummary?: boolean;
}) {
  const [open, setOpen] = useState(false);
  const [drafts, setDrafts] = useState<Drafts>({});
  const trigger = useRef<HTMLButtonElement>(null);
  const nodes = flatten(children);
  const searches = nodes.filter((child) => isValidElement(child) && child.type === RecordSearchField);
  const filters = nodes.filter((child): child is ReactElement<FilterProps> => isValidElement<FilterProps>(child) && child.type === RecordFilterField);
  const other = nodes.filter((child) => !searches.includes(child) && !filters.includes(child as ReactElement<FilterProps>));
  const key = (element: ReactElement, index: number) => String(element.key ?? index);
  const current = (element: ReactElement<FilterProps>) => element.props.value;
  const initial = (element: ReactElement<FilterProps>) => element.props.options[0]?.value ?? "";
  const active = filters.filter((element) => current(element) !== initial(element));
  function begin() {
    setDrafts(Object.fromEntries(filters.map((element, index) => [key(element, index), current(element)])));
    setOpen(true);
  }
  function apply() {
    setOpen(false);
    filters.forEach((element, index) => {
      const next = drafts[key(element, index)] ?? current(element);
      if (next !== element.props.value) element.props.onChange(next);
    });
  }
  const summary = active.map((element) => {
    const props = element.props;
    return `${props.label}: ${props.options.find((option) => option.value === props.value)?.label ?? props.value}`;
  }).join(" · ");
  return <div data-ui="record-list-controls" role={label ? "group" : undefined} aria-label={label} className={cn("@container mt-5 min-w-0 border-y border-divider bg-transparent py-5", className)}>
    <div className={cn("grid min-w-0 grid-cols-[minmax(0,1fr)_auto] items-end gap-3", other.length > 0 && "@min-[48rem]:grid-cols-[minmax(0,1fr)_auto_auto]")}>
      {searches.length ? <div className="min-w-0 flex-1">{searches}</div> : null}
      {filters.length ? <Button ref={trigger} variant="secondary" className="relative shrink-0 px-3" aria-label={active.length ? `Filters, ${active.length} active` : "Filters"} title="Filters" aria-haspopup="dialog" onClick={begin}><SlidersHorizontal className="size-5" aria-hidden="true" />{active.length ? <Badge tone="info">{active.length}</Badge> : null}</Button> : null}
      {other}
    </div>
    {showFilterSummary && summary ? <p className="mt-3 text-sm leading-5 text-text-secondary">{summary}</p> : null}
    {open ? <Modal hideHeader={contextual} anchorRef={contextual ? trigger : undefined} title={filterTitle} closeLabel="Close filters" returnFocusRef={trigger} dirty={false} onClose={() => setOpen(false)} footer={(requestClose) => <FormActions className="justify-end pt-0"><Button variant="ghost" onClick={() => setDrafts(Object.fromEntries(filters.map((element, index) => [key(element, index), initial(element)])))}>Reset filters</Button><Button variant="secondary" onClick={requestClose}>Cancel</Button><Button onClick={apply}>Apply filters</Button></FormActions>}>
      <div className="space-y-5">{filters.map((element, index) => {
        const id = key(element, index);
        return cloneElement(element as ReactElement<FilterProps>, { key: id, value: String(drafts[id] ?? element.props.value), onChange: (value: string) => setDrafts((prior) => ({ ...prior, [id]: value })) });
      })}</div>
    </Modal> : null}
  </div>;
}

export function RecordFilterField({ label, value, onChange, options }: FilterProps) {
  return <label className="block min-w-0 text-sm font-normal text-heading">{label}
    <Select className="mt-2 block" value={value} onChange={(event) => onChange(event.target.value)}>
      {options.map((option) => <option key={option.value} value={option.value}>{option.label}</option>)}
    </Select>
  </label>;
}

export function RecordSearchField({ label, placeholder, value, onChange, inputRef }: {
  label: string; placeholder: string; value: string; onChange(value: string): void; inputRef?: Ref<HTMLInputElement>;
}) {
  return <label className="block min-w-0 text-sm font-normal text-heading"><span className="sr-only">{label}</span>
    <span className="relative block">
      <Search className="pointer-events-none absolute left-3 top-1/2 size-4 -translate-y-1/2 text-text-secondary" aria-hidden="true" />
      <Input ref={inputRef} type="search" className="pl-10 font-normal" placeholder={placeholder} value={value} onChange={(event) => onChange(event.target.value)} />
    </span>
  </label>;
}

export function RecordResultsStatus({ children, actions }: { children: ReactNode; actions?: ReactNode }) {
  return <div data-ui="record-results-status" className="flex min-w-0 flex-wrap items-center justify-between gap-x-4 gap-y-2 py-4"><p role="status" className="text-sm leading-5 text-text-secondary">{children}</p>{actions}</div>;
}
