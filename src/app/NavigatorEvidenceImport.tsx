import { CheckCircle2, Copy, ExternalLink, FileText, ShieldCheck } from "lucide-react";
import { useEffect, useState } from "react";
import { supabase } from "../lib/supabase";
import { Badge } from "../ui/badge";
import { Button } from "../ui/button";
import { Section, SectionContent, SectionHeader } from "../ui/section";
import { Input } from "../ui/input";

type RequestResult = { requestId: string; expiresAt: string; familyAuthorisationUrl: string };
type PreviewResult = {
  attemptId: string | null;
  match: { status: "match" | "name_confirmation_required"; reason: string };
  package: { sourceVersion: string; items: unknown[]; seal: { sealedAt: string } };
  pdf: { filename: string; sha256: string; size: number };
  alreadyImported: { committed_at: string } | null;
};

async function authenticatedPost<T>(path: string, body: unknown): Promise<T> {
  const session = await supabase?.auth.getSession();
  const token = session?.data.session?.access_token;
  if (!token) throw new Error("Sign in again before continuing.");
  const response = await fetch(path, {
    method: "POST",
    headers: { Authorization: `Bearer ${token}`, "Content-Type": "application/json" },
    body: JSON.stringify(body),
  });
  const result = await response.json().catch(() => ({ code: "The request could not be completed." })) as T & { code?: string };
  if (!response.ok) throw new Error(result.code ?? "The request could not be completed.");
  return result;
}

export function NavigatorEvidenceImport({ patientId }: { patientId: string }) {
  const [request, setRequest] = useState<RequestResult | null>(null);
  const [preview, setPreview] = useState<PreviewResult | null>(null);
  const [nameReason, setNameReason] = useState("");
  const [notice, setNotice] = useState<string | null>(null);
  const [pending, setPending] = useState(false);

  useEffect(() => {
    const query = new URLSearchParams(window.location.search);
    const requestId = query.get("navigator_request");
    const authorisationCode = query.get("navigator_code");
    if (!requestId || !authorisationCode) return;
    setPending(true);
    authenticatedPost<PreviewResult>("/api/navigator-import/preview", { requestId, authorisationCode })
      .then((result) => {
        setPreview(result);
        setNotice(result.alreadyImported ? `This release was already imported on ${new Date(result.alreadyImported.committed_at).toLocaleDateString("en-AU")}.` : "The family authorised this transfer. Review the match before importing.");
        window.history.replaceState({}, "", `${window.location.pathname}${window.location.hash}`);
      })
      .catch((error) => setNotice(error instanceof Error ? error.message : "The transfer could not be previewed."))
      .finally(() => setPending(false));
  }, []);

  async function createRequest() {
    setPending(true);
    setNotice(null);
    try {
      const result = await authenticatedPost<RequestResult>("/api/navigator-import/requests", { patientId });
      setRequest(result);
    } catch (error) {
      setNotice(error instanceof Error ? error.message : "The request could not be created.");
    } finally {
      setPending(false);
    }
  }

  async function confirm() {
    if (!preview?.attemptId) return;
    setPending(true);
    setNotice(null);
    try {
      await authenticatedPost("/api/navigator-import/confirm", {
        attemptId: preview.attemptId,
        nameConfirmationReason: preview.match.status === "name_confirmation_required" ? nameReason : undefined,
      });
      setNotice("Navigator evidence and the original report were imported as one complete record.");
      setPreview(null);
    } catch (error) {
      setNotice(error instanceof Error ? error.message : "The import did not complete. Nothing was added.");
    } finally {
      setPending(false);
    }
  }

  return (
    <Section>
      <SectionHeader>
        <div className="flex flex-wrap items-start justify-between gap-3">
          <div>
            <h2 className="font-serif text-2xl text-heading">Import from Navigator</h2>
            <p className="mt-1 text-sm text-text-secondary">The family chooses a released assessment and authorises both parts of the transfer.</p>
          </div>
          <Badge tone={preview ? "success" : "info"}>Family authorised</Badge>
        </div>
      </SectionHeader>
      <SectionContent className="space-y-4">
        {notice ? <div role="status" className="rounded-xl bg-info-light p-4 text-sm text-info">{notice}</div> : null}
        {!request && !preview ? <Button disabled={pending} onClick={() => void createRequest()}><ShieldCheck className="h-4 w-4" />{pending ? "Creating..." : "Create transfer request"}</Button> : null}
        {request ? <Section className="py-4">
          <p className="font-semibold text-heading">Share this private link with the family</p>
          <p className="mt-1 text-sm text-text-secondary">It expires on {new Date(request.expiresAt).toLocaleDateString("en-AU")} and can be used once.</p>
          <p className="mt-3 break-all rounded-lg bg-workspace-bg p-3 text-sm text-text-secondary">{request.familyAuthorisationUrl}</p>
          <div className="mt-3 flex flex-wrap gap-2">
            <Button variant="secondary" onClick={() => void navigator.clipboard.writeText(request.familyAuthorisationUrl)}><Copy className="h-4 w-4" />Copy link</Button>
            <Button variant="ghost" onClick={() => window.open(request.familyAuthorisationUrl, "_blank", "noopener,noreferrer")}><ExternalLink className="h-4 w-4" />Open Navigator</Button>
          </div>
        </Section> : null}
        {preview ? <Section className="space-y-4 py-4">
          <div className="flex items-center gap-3"><CheckCircle2 className="h-5 w-5 text-primary" /><div><Badge tone={preview.match.status === "match" ? "success" : "warning"}>{preview.match.status === "match" ? "Patient details match" : "First name needs confirmation"}</Badge><p className="text-sm text-text-secondary">{preview.package.items.length} structured items · release {preview.package.sourceVersion}</p></div></div>
          <div className="flex items-start gap-3 rounded-lg bg-workspace-bg p-3"><FileText className="mt-0.5 h-5 w-5 text-primary" /><div><p className="font-semibold text-heading">{preview.pdf.filename}</p><p className="text-xs text-text-secondary">Original PDF · {(preview.pdf.size / 1024).toFixed(0)} KB · SHA-256 {preview.pdf.sha256.slice(0, 12)}…</p></div></div>
          {preview.match.status === "name_confirmation_required" ? <label className="block text-sm font-medium text-heading">Reason this is the same patient<Input className="mt-2" value={nameReason} onChange={(event) => setNameReason(event.target.value)} /></label> : null}
          <Button disabled={pending || Boolean(preview.alreadyImported) || (preview.match.status === "name_confirmation_required" && !nameReason.trim())} onClick={() => void confirm()}>{pending ? "Importing..." : "Confirm complete import"}</Button>
        </Section> : null}
      </SectionContent>
    </Section>
  );
}
