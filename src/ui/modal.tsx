import { ArrowLeft, X } from "lucide-react";
import { useEffect, useLayoutEffect, useId, useRef, useState, type ReactNode, type RefObject } from "react";
import { createPortal } from "react-dom";
import { beforeAppNavigation } from "../app/app-navigation";
import { Button } from "./button";
import { FormActions } from "./form";

export type ModalProps = {
  title: string;
  /** Keep the accessible title while omitting the visual header. */
  hideHeader?: boolean;
  /** A compact modal positioned beside its triggering control. */
  anchorRef?: RefObject<HTMLElement | null>;
  onClose(): void;
  /** Dismiss local state when navigation already has a destination. */
  onNavigateAway?(): void;
  children: ReactNode;
  /** Optional actions receive the same protected dismissal as Escape and the close control. */
  footer?(requestClose: () => void): ReactNode;
  busy?: boolean;
  dirty?: boolean;
  description?: ReactNode;
  context?: ReactNode;
  closeLabel?: string;
  /** Use only when a specific field should precede the first available field. */
  initialFocusSelector?: string;
  /** Change only after an acknowledged save or an intentional reset. */
  resetKey?: string | number;
  returnFocusRef?: RefObject<HTMLElement | null>;
  backAction?: { label: string; onBack(): void };
};

type ModalLayer = { closed: boolean; restore(): void };
const modalLayers: ModalLayer[] = [];

/** A protected editing surface. The caller owns save outcomes and disabled form controls. */
export function Modal({ anchorRef, hideHeader = false, title, onClose, onNavigateAway, children, footer, busy = false, dirty, context, description, closeLabel = "Close dialog", initialFocusSelector, resetKey, returnFocusRef, backAction }: ModalProps) {
  const [changed, setChanged] = useState(false);
  const [confirmDiscard, setConfirmDiscard] = useState(false);
  const id = useId();
  const dialog = useRef<HTMLDivElement>(null);
  const [position, setPosition] = useState({ top: 16, left: 16 });
  const heading = useRef<HTMLHeadingElement>(null);
  const content = useRef<HTMLDivElement>(null);
  const keepEditing = useRef<HTMLButtonElement>(null);
  const lastEditingFocus = useRef<HTMLElement | null>(null);
  const status = useRef({ busy, dirty: dirty ?? changed, confirmDiscard });
  const close = useRef(onClose);
  const navigateAway = useRef(onNavigateAway ?? onClose);
  const performingLeave = useRef(false);
  const pendingLeave = useRef<(() => void) | null>(null);
  status.current = { busy, dirty: dirty ?? changed, confirmDiscard };
  close.current = onClose;
  navigateAway.current = onNavigateAway ?? onClose;

  function completeLeave(action: () => void) {
    performingLeave.current = true;
    try { action(); } finally { performingLeave.current = false; }
  }
  function requestLeave(action: () => void) {
    if (status.current.busy) return;
    if (status.current.dirty) {
      if (content.current?.contains(document.activeElement)) lastEditingFocus.current = document.activeElement as HTMLElement;
      pendingLeave.current = action;
      setConfirmDiscard(true);
    } else completeLeave(action);
  }
  function requestClose() { requestLeave(() => close.current()); }

  useLayoutEffect(() => {
    if (!anchorRef) return;
    const place = () => {
      const anchor = anchorRef.current?.getBoundingClientRect();
      const panel = dialog.current?.getBoundingClientRect();
      if (!anchor || !panel) return;
      const gutter = 16;
      const below = anchor.bottom + 8;
      const top = below + panel.height <= window.innerHeight - gutter ? below : anchor.top - panel.height - 8;
      setPosition({ left: Math.max(gutter, Math.min(anchor.right - panel.width, window.innerWidth - panel.width - gutter)), top: Math.max(gutter, Math.min(top, window.innerHeight - panel.height - gutter)) });
    };
    place();
    window.addEventListener("resize", place);
    return () => window.removeEventListener("resize", place);
  }, [anchorRef]);

  useEffect(() => { setChanged(false); }, [resetKey]);

  useEffect(() => {
    const previousFocus = document.activeElement as HTMLElement | null;
    const previousOverflow = document.body.style.overflow;
    const background: { element: HTMLElement; inert: boolean }[] = [];
    const overlay = dialog.current?.parentElement;
    for (const sibling of Array.from(document.body.children)) {
      if (sibling !== overlay && sibling instanceof HTMLElement) {
        background.push({ element: sibling, inert: sibling.inert });
        sibling.inert = true;
      }
    }
    document.body.style.overflow = "hidden";
    const layer: ModalLayer = {
      closed: false,
      restore() {
        background.forEach(({ element, inert }) => { element.inert = inert; });
        document.body.style.overflow = previousOverflow;
        if (previousFocus?.isConnected && previousFocus !== document.body) previousFocus.focus();
        else returnFocusRef?.current?.focus();
      },
    };
    modalLayers.push(layer);
    const preferredField = initialFocusSelector ? content.current?.querySelector<HTMLElement>(initialFocusSelector) : null;
    const initialField = preferredField && isAvailable(preferredField) ? preferredField : Array.from(content.current?.querySelectorAll<HTMLElement>("input, select, textarea") ?? []).find(isAvailable);
    (initialField ?? heading.current)?.focus();

    const keyboard = (event: KeyboardEvent) => {
      if (event.defaultPrevented || dialog.current?.parentElement?.inert || dialog.current?.closest("[inert]")) return;
      if (event.key === "Escape") {
        event.preventDefault();
        if (status.current.confirmDiscard) setConfirmDiscard(false);
        else requestClose();
      }
      if (event.key !== "Tab") return;
      const targets = Array.from(dialog.current?.querySelectorAll<HTMLElement>('button, input, select, textarea, a[href], summary, [tabindex], [contenteditable="true"]') ?? []).filter((element) => element.tabIndex >= 0 && isAvailable(element));
      const first = targets[0];
      const last = targets.at(-1);
      if (!first) { event.preventDefault(); heading.current?.focus(); }
      else if (event.shiftKey && (document.activeElement === first || !dialog.current?.contains(document.activeElement))) { event.preventDefault(); last?.focus(); }
      else if (!event.shiftKey && (document.activeElement === last || !dialog.current?.contains(document.activeElement))) { event.preventDefault(); first.focus(); }
    };
    const leaving = (event: BeforeUnloadEvent) => {
      if (status.current.dirty || status.current.busy) { event.preventDefault(); event.returnValue = ""; }
    };
    const navigating = (event: Event) => {
      if (event.defaultPrevented || performingLeave.current) return;
      if (status.current.busy || (status.current.dirty && !window.confirm("Discard your unsaved changes and leave this record?"))) { event.preventDefault(); return; }
      navigateAway.current();
    };
    document.addEventListener("keydown", keyboard);
    window.addEventListener("beforeunload", leaving);
    window.addEventListener(beforeAppNavigation, navigating);
    return () => {
      document.removeEventListener("keydown", keyboard);
      window.removeEventListener("beforeunload", leaving);
      window.removeEventListener(beforeAppNavigation, navigating);
      layer.closed = true;
      // Unwind nested locks in reverse mount order when navigation removes the parent first.
      while (modalLayers.at(-1)?.closed) modalLayers.pop()?.restore();
    };
  }, []);

  useEffect(() => {
    if (confirmDiscard) keepEditing.current?.focus();
    else if (lastEditingFocus.current?.isConnected) lastEditingFocus.current.focus();
  }, [confirmDiscard]);

  return createPortal(<div className={anchorRef ? "fixed inset-0 z-50 bg-darkest/10" : "fixed inset-0 z-50 flex items-stretch justify-center bg-darkest/40 md:items-center md:p-6"} onClick={(event) => { if (event.target === event.currentTarget) requestClose(); }}>
    <div ref={dialog} role="dialog" aria-modal="true" aria-labelledby={`${id}-title`} aria-describedby={description || context ? `${id}-description` : undefined} aria-busy={busy || undefined} style={anchorRef ? { position: "absolute", ...position } : undefined} className={anchorRef ? "threadline-modal flex max-h-[calc(100dvh-2rem)] w-[calc(100vw-2rem)] max-w-sm min-w-0 flex-col overflow-hidden rounded-2xl bg-surface shadow-modal" : "threadline-modal flex h-dvh w-full min-w-0 flex-col overflow-hidden bg-surface md:h-auto md:max-h-[calc(100dvh-3rem)] md:max-w-3xl md:rounded-2xl md:shadow-modal"}>
      {hideHeader ? <h2 ref={heading} id={`${id}-title`} tabIndex={-1} className="sr-only">{title}</h2> : <header className={anchorRef ? "flex shrink-0 items-start justify-between gap-3 border-b border-divider px-5 py-4" : "flex shrink-0 items-start justify-between gap-4 border-b border-divider px-5 py-6 md:px-7"}>
        <div className="min-w-0">{backAction ? <Button variant="ghost" className="-ml-3 mb-2" disabled={busy} onClick={() => requestLeave(backAction.onBack)}><ArrowLeft className="size-4" aria-hidden="true" />{backAction.label}</Button> : null}<h2 ref={heading} id={`${id}-title`} tabIndex={-1} className={anchorRef ? "text-balance font-serif text-2xl leading-tight text-heading" : "text-balance font-serif text-2xl leading-tight text-heading md:text-3xl"}>{title}</h2>{description || context ? <div id={`${id}-description`} className="mt-3 max-w-prose space-y-2 text-sm leading-6 text-text-secondary">{context ? <p>{context}</p> : null}{description ? <div>{description}</div> : null}</div> : null}</div>
        <Button variant="ghost" className="-mr-2 -mt-1 shrink-0" aria-label={closeLabel} disabled={busy} onClick={requestClose}><X className="size-5" aria-hidden="true" /></Button>
      </header>}
      <div className={anchorRef ? "min-h-0 min-w-0 flex-1 overflow-y-auto overscroll-contain px-5 py-4" : "min-h-0 min-w-0 flex-1 overflow-y-auto overscroll-contain px-5 py-6 md:px-7"}>
        {confirmDiscard ? <section aria-labelledby={`${id}-discard`} className="flex flex-col gap-4"><h3 id={`${id}-discard`} className="text-lg font-semibold text-heading">Discard your unsaved changes?</h3><p className="max-w-prose text-sm text-text-secondary">Leaving removes the changes currently in this form.</p><FormActions><Button ref={keepEditing} onClick={() => setConfirmDiscard(false)}>Keep editing</Button><Button variant="danger" onClick={() => { status.current.dirty = false; if (pendingLeave.current) completeLeave(pendingLeave.current); }}>Discard changes</Button></FormActions></section> : null}
        <div ref={content} className="modal-content" hidden={confirmDiscard} onFocusCapture={(event) => { lastEditingFocus.current = event.target as HTMLElement; }} onChangeCapture={() => setChanged(true)} onResetCapture={() => setChanged(false)}>{children}</div>
      </div>
      {footer && !confirmDiscard ? <div data-ui="modal-actions" className={anchorRef ? "shrink-0 border-t border-divider bg-surface px-5 py-4" : "shrink-0 border-t border-divider bg-surface px-5 py-4 md:px-7"}>{footer(requestClose)}</div> : null}
    </div>
  </div>, document.body);
}

function isAvailable(element: HTMLElement) {
  if (element.matches(':disabled, input[type="hidden"]') || element.closest("[hidden], [inert]")) return false;
  let parent: HTMLElement | null = element;
  while (parent) {
    const style = window.getComputedStyle(parent);
    if (style.display === "none" || style.visibility === "hidden") return false;
    if (parent instanceof HTMLDetailsElement && !parent.open && !parent.querySelector(":scope > summary")?.contains(element)) return false;
    parent = parent.parentElement;
  }
  return true;
}
