import type { HTMLAttributes, ReactNode } from "react";
import { displayDate } from "../domain/longitudinal";
import { sentenceLabel } from "../domain/story";
import { Badge, type BadgeTone } from "./badge";
import { InlineDisclosure } from "./inline-disclosure";
import { cn } from "./utils";

export function RecordTimeline({ label, children, hidden = false, variant = "timeline", className }: { label: string; children: ReactNode; hidden?: boolean; variant?: "timeline" | "request"; className?: string }) {
  return <ol data-ui="record-timeline" data-variant={variant} aria-label={label} hidden={hidden} className={hidden ? "hidden" : cn("mt-3 divide-y divide-divider", className)}>{children}</ol>;
}

export function RecordHeading({ level = 3, className, ...props }: HTMLAttributes<HTMLHeadingElement> & { level?: 3 | 4 | 5 }) {
  const Heading = `h${level}` as "h3" | "h4" | "h5";
  return <Heading data-ui="record-heading" className={cn("min-w-0 break-words text-base font-semibold leading-[1.5] text-heading first-letter:uppercase", className)} {...props} />;
}

export function RecordMetadata({ className, ...props }: HTMLAttributes<HTMLDivElement>) {
  return <div data-ui="record-metadata" className={cn("flex min-w-0 flex-wrap items-baseline gap-x-2 gap-y-1 text-xs font-normal leading-[1.5] text-text-secondary", className)} {...props} />;
}

export function RecordText({ className, ...props }: HTMLAttributes<HTMLParagraphElement>) {
  return <p data-ui="record-text" className={cn("min-w-0 whitespace-pre-wrap break-words text-sm font-normal leading-6 text-heading", className)} {...props} />;
}

export function RecordTimelineEntry({ title, date, dateLabel, dateFallback = "No date recorded", kind, kindTone = "info", metadata, source, sourceRecordKey, sourceLabel = "Source details", sourceDetails, sourceDisclosure, inlineDisclosure = false, informant, badge, badgePlacement = "heading", headingLevel = 3, hidden = false, variant = "timeline", actions, children }: {
  title: string;
  hidden?: boolean;
  date: string | null;
  dateLabel?: string;
  dateFallback?: string;
  kind?: string;
  kindTone?: BadgeTone;
  metadata?: ReactNode;
  source: string;
  sourceRecordKey?: string;
  sourceLabel?: string;
  sourceDetails?: ReactNode;
  sourceDisclosure?: ReactNode;
  inlineDisclosure?: boolean;
  informant?: string;
  badge?: ReactNode;
  badgePlacement?: "heading" | "metadata";
  headingLevel?: 3 | 4 | 5;
  variant?: "timeline" | "request";
  actions?: ReactNode;
  children?: ReactNode;
}) {
  const request = variant === "request";
  const metadataBadge = badgePlacement === "metadata" ? badge : null;
  const recordedDate = date ? <time dateTime={date}>{dateLabel ? `${dateLabel} ` : ""}{displayDate(date)}</time> : <span>{dateFallback}</span>;
  const attribution = sourceDisclosure ?? <div data-ui="record-source" className="mt-4 min-w-0 space-y-1 text-xs font-normal leading-[1.5] text-text-secondary">
    <p>Source: {sentenceLabel(source || "Recorded in Threadline")}</p>
    {sourceRecordKey ? <p className="[overflow-wrap:anywhere]">Record reference: {sourceRecordKey}</p> : null}
    {sourceDetails ? inlineDisclosure ? <InlineDisclosure label={sourceLabel} accessibleLabel={`${sourceLabel} for ${title}${informant ? `, ${informant}` : ""}${date ? `, ${displayDate(date)}` : ""}`}>{sourceDetails}</InlineDisclosure> : <details className="mt-2">
      <summary className="min-h-11 cursor-pointer content-center text-sm font-semibold text-link">{sourceLabel}</summary>
      <div className="mt-2 text-sm leading-[1.7]">{sourceDetails}</div>
    </details> : null}
  </div>;
  return <li data-ui="record-timeline-entry" hidden={hidden} className={hidden ? "hidden" : request ? "py-5" : "grid gap-2 py-5 sm:grid-cols-[8rem_minmax(0,1fr)] sm:gap-3"}>
    {!request ? <div className="text-xs leading-[1.5] text-text-secondary sm:pt-1">{recordedDate}</div> : null}
    <article className="min-w-0">
      <div className="flex min-w-0 flex-wrap items-start justify-between gap-x-4 gap-y-3">
        <div className="min-w-0 flex-1 basis-56">
          <header>
            <div className="flex min-w-0 flex-wrap items-start gap-x-3 gap-y-2"><RecordHeading level={headingLevel} className="flex-1 basis-48">{title}</RecordHeading>{badgePlacement === "heading" ? badge : null}</div>
            {kind || informant || metadata || request || metadataBadge ? <RecordMetadata className="mt-1.5">
              {kind ? <Badge tone={kindTone}>{kind}</Badge> : null}
              {metadataBadge}
              {informant ? <>{kind || metadataBadge ? <span aria-hidden="true">·</span> : null}<span className="first-letter:uppercase">{informant}</span></> : null}
              {metadata ? <>{kind || metadataBadge || informant ? <span aria-hidden="true">·</span> : null}<span>{metadata}</span></> : null}
              {request ? <>{kind || metadataBadge || informant || metadata ? <span aria-hidden="true">·</span> : null}{recordedDate}</> : null}
            </RecordMetadata> : null}
          </header>
        </div>
        {actions ? <div className="ml-auto min-w-0 max-w-full self-start">{actions}</div> : null}
      </div>
      {children ? <div data-ui="record-content" className="mt-3 min-w-0 max-w-prose space-y-2 text-sm leading-[1.7] text-text-primary">{children}</div> : null}
      {attribution}
    </article>
  </li>;
}
