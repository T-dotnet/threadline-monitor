import { Plus, Upload } from "lucide-react";
import { useEffect, useId, useRef, useState } from "react";
import { Button, type ButtonProps } from "../ui/button";
import { FormActions } from "../ui/form";
import { Modal } from "../ui/modal";
import { SectionNavigation } from "../ui/section-navigation";
import { AddMeasureForm } from "./AddMeasureForm";
import { EvidenceImportActions } from "./EvidenceImportActions";
import { useDemo } from "./use-demo";

export function RequestMeasureAction({ patientId, variant = "secondary", mode = "collect" }: { patientId: string; variant?: ButtonProps["variant"]; mode?: "collect" | "import" }) {
  const { state, user } = useDemo();
  const [open, setOpen] = useState(false);
  const [busy, setBusy] = useState(false);
  const [saved, setSaved] = useState<string | null>(null);
  const [method, setMethod] = useState<"request" | "import">("request");
  const methodId = useId();
  const trigger = useRef<HTMLButtonElement>(null);
  const status = useRef<HTMLParagraphElement>(null);
  const importOnly = mode === "import";
  const label = importOnly ? "Import evidence" : "Collect evidence";
  useEffect(() => { if (saved) status.current?.focus(); }, [saved]);

  if (user?.role !== "clinician") return null;

  return <>
    <Button ref={trigger} variant={variant} aria-haspopup="dialog" onClick={() => { setSaved(null); setBusy(false); setMethod("request"); setOpen(true); }}>{importOnly ? <Upload className="size-4" aria-hidden="true" /> : <Plus className="size-4" aria-hidden="true" />}{label}</Button>
    {open ? <Modal title={label} context={state.patients.find((item) => item.id === patientId)?.givenName} busy={busy} resetKey={saved ?? undefined} returnFocusRef={trigger} onClose={() => setOpen(false)}>
      {saved ? <div className="space-y-5"><p ref={status} role="status" tabIndex={-1} className="text-heading">{saved}</p><FormActions><Button onClick={() => setOpen(false)}>Done</Button></FormActions></div> : importOnly ? <EvidenceImportActions patientId={patientId} onBusyChange={setBusy} onSaved={setSaved} /> : <div className="space-y-5">
        <fieldset disabled={busy} className="min-w-0">
          <SectionNavigation<"request" | "import"> id={methodId} label="Evidence collection method" mode="tabs" value={method} onChange={(value) => setMethod(value === "import" ? "import" : "request")} panelId={`${methodId}-panel`} items={[{ value: "request", label: "Request measure" }, { value: "import", label: "Import evidence" }]} />
        </fieldset>
        <div id={`${methodId}-panel`} role="tabpanel" aria-labelledby={`${methodId}-${method}`}>
          <div hidden={method !== "request"}><AddMeasureForm patientId={patientId} onBusyChange={setBusy} onSaved={setSaved} /></div>
          <div hidden={method !== "import"}><EvidenceImportActions patientId={patientId} onBusyChange={setBusy} onSaved={setSaved} /></div>
        </div>
      </div>}
    </Modal> : null}
  </>;
}
