import { ChevronRight, CircleAlert } from "lucide-react";
import { useId, type ReactNode, type Ref } from "react";
import { Button } from "./button";
import { cn } from "./utils";

export function ActionNotice({ label, title, description, details, actionLabel, onAction, triggerRef, className, actionPlacement = "heading" }: {
  label: string; title: string; description: ReactNode; details?: ReactNode; actionPlacement?: "heading" | "after-description";
  actionLabel: string; onAction(): void; triggerRef?: Ref<HTMLButtonElement>; className?: string;
}) {
  const descriptionId = useId();
  return <section aria-label={label} aria-live="polite" data-ui="action-notice" className={cn("grid w-full min-w-0 grid-cols-[1.25rem_minmax(0,1fr)] items-baseline gap-x-3 gap-y-1 rounded-xl border-0 bg-primary-light p-4 text-heading sm:grid-cols-[1.25rem_minmax(0,1fr)_auto]", className)}>
    <CircleAlert className="col-start-1 row-start-1 size-5 self-center" aria-hidden="true" />
    <p className="col-start-2 row-start-1 min-w-0 text-base font-semibold leading-6">{title}</p>
    {actionPlacement === "after-description" ? <div className="col-start-2 row-start-2 min-w-0 break-words text-sm leading-5 sm:col-end-4">
      <span id={descriptionId}>{description}</span>{" "}
      <Button ref={triggerRef} variant="link" className="ml-2 inline-flex align-baseline text-link leading-5" aria-describedby={descriptionId} aria-haspopup="dialog" onClick={onAction}>{actionLabel}<ChevronRight className="size-4" aria-hidden="true" /></Button>
    </div> : <>
    <Button ref={triggerRef} variant="link" className="col-start-2 row-start-3 justify-self-start self-baseline text-link leading-6 sm:col-start-3 sm:row-start-1 sm:justify-self-end" aria-describedby={descriptionId} aria-haspopup="dialog" onClick={onAction}>{actionLabel}<ChevronRight className="size-4" aria-hidden="true" /></Button>
    <p id={descriptionId} className="col-start-2 row-start-2 min-w-0 break-words text-sm leading-5 sm:col-start-2 sm:col-end-4">{description}</p>
    </>}
    {details ? <div className="col-start-2 row-start-4 sm:col-start-2 sm:col-end-4 sm:row-start-3">{details}</div> : null}
  </section>;
}
