import { Upload } from "lucide-react";
import { useRef, useState } from "react";
import { syntheticNavigatorEvidencePackage, syntheticSnap5Exchange } from "../data/import-fixtures";
import { Button } from "../ui/button";
import { FormActions, FormIntro } from "../ui/form";
import { Section } from "../ui/section";
import { useDemo } from "./use-demo";

export function EvidenceImportActions({ patientId, onBusyChange, onSaved }: {
  patientId: string; onBusyChange?(busy: boolean): void; onSaved?(message: string): void;
}) {
  const demo = useDemo();
  const [preview, setPreview] = useState<"evidence" | "measurement" | null>(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const [notice, setNotice] = useState("");
  const saving = useRef(false);

  if (demo.user?.role !== "clinician") return null;

  function choose(kind: "evidence" | "measurement") {
    setPreview(kind); setError(""); setNotice("");
  }

  async function runImport() {
    if (!preview || saving.current) return;
    saving.current = true; setBusy(true); onBusyChange?.(true); setError("");
    let message = "";
    try {
      if (preview === "evidence") await demo.importEvidencePackage(patientId, { ...syntheticNavigatorEvidencePackage, subject: { ...syntheticNavigatorEvidencePackage.subject, externalId: patientId } });
      else await demo.importMeasurement(patientId, { ...syntheticSnap5Exchange, subject: { ...syntheticSnap5Exchange.subject, externalId: patientId } });
      message = preview === "evidence" ? "Evidence Package imported. Its source snapshot is immutable." : "Historical measurement imported. Original responses and dates were retained.";
      setPreview(null); setNotice(message);
    } catch (failure) {
      setError(failure instanceof Error ? failure.message : "The import did not complete. Try again.");
    } finally {
      saving.current = false; setBusy(false); onBusyChange?.(false);
    }
    if (message) onSaved?.(message);
  }

  return <div className="space-y-5">
    <FormIntro>Import existing measurements or an evidence package. Review the source before adding it to this record.</FormIntro>
    {notice ? <p role="status" className="rounded-xl bg-info-light p-4 text-sm text-info">{notice}</p> : null}
    {preview ? <Section className="space-y-4 pt-4">
      <div><p className="text-sm font-semibold text-text-secondary">Import preview</p><h3 className="mt-2 text-lg font-semibold text-heading">{preview === "evidence" ? "Synthetic Navigator Evidence Package" : "Synthetic snap5.org ecosystem measurement"}</h3></div>
      <p className="text-sm leading-6 text-text-secondary">{preview === "evidence" ? "The original package, source dates and separate perspectives will be retained. Candidate goals remain unconfirmed evidence for clinician review." : "The original instrument version, responses, person reporting and source dates will be retained. This synthetic example uses the interim SWAN definition."}</p>
      <p className="text-sm leading-6 text-text-secondary">The import checks the patient match, transfer authorisation and checksum before saving. Importing the same source version again keeps the existing record.</p>
      {error ? <p role="alert" className="rounded-xl bg-error-light p-3 text-sm text-error">{error}</p> : null}
      <FormActions>
        <Button disabled={busy} onClick={() => void runImport()}>{busy ? "Importing..." : "Authorise import"}</Button>
        <Button variant="ghost" disabled={busy} onClick={() => { setPreview(null); setError(""); }}>Cancel</Button>
      </FormActions>
    </Section> : <div className="space-y-4">
      <p className="text-sm leading-6 text-text-secondary">Choose a synthetic source to preview.</p>
      <FormActions>
        <Button onClick={() => choose("measurement")}><Upload className="size-4" aria-hidden="true" />Import from SNAP-5 ecosystem</Button>
        <Button variant="secondary" onClick={() => choose("evidence")}>Preview Evidence Package</Button>
      </FormActions>
    </div>}
  </div>;
}
