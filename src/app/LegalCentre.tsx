import { Disclosure } from "../ui/disclosure";
import { FileCheck2, Scale } from "lucide-react";
import { useEffect, useState } from "react";
import { supabase } from "../lib/supabase";
import { legalPolicies } from "../legal/policies";
import { Badge } from "../ui/badge";
import { Button } from "../ui/button";
import { EmptyState, Section, SectionContent, SectionHeader } from "../ui/section";

interface Acceptance { id: string; accepted_at: string; policy_documents: { title: string; version: number; status: string } | null; }
interface Consent { id: string; purpose: string; decision: string; occurred_at: string; authority_basis: string; }

export function LegalCentre({ onOpenDocument }: { onOpenDocument(key: string): void }) {
  const [acceptances, setAcceptances] = useState<Acceptance[]>([]);
  const [consents, setConsents] = useState<Consent[]>([]);
  useEffect(() => { if (!supabase) return; void Promise.all([
    supabase.from("policy_acceptances").select("id,accepted_at,policy_documents(title,version,status)").order("accepted_at", { ascending: false }),
    supabase.from("consent_events").select("id,purpose,decision,occurred_at,authority_basis").order("occurred_at", { ascending: false }).limit(25),
  ]).then(([policyResult, consentResult]) => { if (!policyResult.error) setAcceptances(policyResult.data as unknown as Acceptance[]); if (!consentResult.error) setConsents(consentResult.data as Consent[]); }); }, []);
  return <Section><SectionHeader><div className="flex items-center gap-3"><Scale className="h-5 w-5 text-primary" /><h2 className="text-xl font-medium text-heading">Legal and privacy</h2></div></SectionHeader><SectionContent><p className="text-sm text-text-secondary">Review working drafts, recorded policy versions, and purpose-specific authority or consent events. Final production wording remains subject to specialist review.</p><div className="mt-4 flex flex-wrap gap-2">{legalPolicies.map((policy) => <Button key={policy.key} variant="secondary" onClick={() => onOpenDocument(policy.key)}>{policy.shortTitle}</Button>)}</div><Disclosure className="mt-5 py-4"><summary className="cursor-pointer text-sm font-semibold text-heading">Policy acceptance history</summary><div className="mt-3 space-y-2">{acceptances.map((item) => <div className="flex flex-wrap items-center justify-between gap-2 text-sm" key={item.id}><span>{item.policy_documents?.title ?? "Policy"} v{item.policy_documents?.version ?? "?"}</span><span className="text-text-secondary">{new Date(item.accepted_at).toLocaleString("en-AU")}</span></div>)}{!acceptances.length ? <EmptyState compact className="border-t-0" icon={FileCheck2} title="No policy acceptances recorded" description="Recorded policy acceptances will appear here with the document version and acceptance date." /> : null}</div></Disclosure><Disclosure className="mt-3 py-4"><summary className="cursor-pointer text-sm font-semibold text-heading">Consent and authority history</summary><div className="mt-3 space-y-2">{consents.map((item) => <div className="flex flex-wrap items-center justify-between gap-2 rounded-lg bg-subtle p-3 text-sm" key={item.id}><span><FileCheck2 className="mr-2 inline h-4 w-4 text-primary" />{item.purpose.replaceAll("_", " ")}</span><span className="flex items-center gap-2"><Badge tone={item.decision === "granted" ? "success" : "warning"}>{item.decision}</Badge>{new Date(item.occurred_at).toLocaleDateString("en-AU")}</span></div>)}{!consents.length ? <EmptyState compact className="border-t-0" icon={FileCheck2} title="No consent events recorded" description="Purpose-specific consent and authority events will appear here when recorded." /> : null}</div></Disclosure></SectionContent></Section>;
}
