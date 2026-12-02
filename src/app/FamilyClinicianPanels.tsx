import { Disclosure } from "../ui/disclosure";
import { FormActions, FormField, FormIntro } from "../ui/form";
import { FeedbackNotice, useFeedback } from "../ui/save-feedback";
import { BookOpen, ExternalLink, MessageSquareText, Plus, Send } from "lucide-react";
import { type FormEvent, type RefObject, useId, useRef, useState } from "react";
import { displayDate } from "../domain/longitudinal";
import { Badge } from "../ui/badge";
import { Button, ButtonLink } from "../ui/button";
import { DividerList, EmptyState, Section, SectionContent, SectionHeader } from "../ui/section";
import { RecordHeading, RecordMetadata, RecordText } from "../ui/record-timeline";
import { Input, Textarea, Select } from "../ui/input";
import { Modal } from "../ui/modal";
import { EvidenceInfo } from "../ui/evidence-info";
import { useDemo } from "./use-demo";

export function FamilyClinicianPanels({ patientId }: { patientId: string }) {
  return <div className="mt-6 space-y-6"><CareCommunication patientId={patientId} /><ResourceLibrary patientId={patientId} /></div>;
}

export function CareCommunication({ patientId, appearance = "divider", showReadState = false }: { patientId: string; appearance?: "card" | "divider" | "page"; showReadState?: boolean }) {
  const divider = appearance !== "card";
  const demo = useDemo();
  const { notice, kind: noticeKind, setNotice, setError } = useFeedback();
  const [composing, setComposing] = useState(false);
  const composeTrigger = useRef<HTMLButtonElement>(null);
  const threads = demo.state.careCommunicationThreads.filter((item) => item.patientId === patientId);

  async function reply(event: FormEvent<HTMLFormElement>, threadId: string) {
    event.preventDefault();
    const form = event.currentTarget;
    const body = String(new FormData(form).get("reply"));
    try { await demo.replyCareCommunication(threadId, body); form.reset(); setNotice("Reply recorded in the patient-scoped thread."); }
    catch (error) { setError(message(error)); }
  }

  return <Section className={divider ? "border-0" : undefined}>
    <SectionHeader variant={appearance === "page" ? "page" : "section"} className={divider ? "border-b border-divider pt-0 pb-5" : undefined} heading="Messages"
      description={showReadState ? "Questions and clarifications shared with your care team." : "Structured questions and clarifications within this client record."} icon={<MessageSquareText />}
      actions={<Button ref={composeTrigger} variant="secondary" aria-haspopup="dialog" onClick={(event) => { composeTrigger.current = event.currentTarget; setComposing(true); }}>New message</Button>} />
    <SectionContent className={divider ? "pt-5 pb-0" : undefined}>
      <FeedbackNotice tone="warning" className="mt-0"><strong>Not for urgent help.</strong> This area is not continuously monitored, does not triage messages, and does not send anything outside Threadline.</FeedbackNotice>
      <FeedbackNotice tone={noticeKind}>{notice}</FeedbackNotice>
      {threads.length ? <DividerList className="mt-5 border-y border-divider">{threads.map((thread) => {
        const entries = demo.state.careCommunicationEntries.filter((entry) => entry.threadId === thread.id).sort((a, b) => a.createdAt.localeCompare(b.createdAt) || a.id.localeCompare(b.id));
        const latestDate = entries.at(-1)?.createdAt;
        const received = entries.filter((entry) => entry.authorId !== demo.user?.id).at(-1);
        const receipt = demo.state.messageReadReceipts?.find((item) => item.threadId === thread.id && item.userId === demo.user?.id);
        const unread = showReadState && received && (!receipt || receipt.readThroughAt < received.createdAt);
        return <Disclosure key={thread.id} className="border-t-0 py-5">
          <summary className="cursor-pointer"><div className="flex min-w-0 flex-wrap items-start justify-between gap-3">
            <div className="min-w-0 flex-1 basis-48"><RecordHeading>{thread.subject}</RecordHeading><RecordMetadata className="mt-1.5">
              <Badge tone="info" className="capitalize">{thread.communicationType.replaceAll("_", " ")}</Badge>
              <span>· {entries.length} {entries.length === 1 ? "entry" : "entries"}</span>
              {latestDate ? <><span aria-hidden="true">·</span><time dateTime={latestDate}>{displayDate(latestDate)}</time></> : null}
            </RecordMetadata></div>
            <div className="flex flex-wrap gap-2">{unread ? <Badge tone="warning">Unread</Badge> : null}<Badge tone={thread.status === "open" ? "success" : "neutral"} className="capitalize">{thread.status}</Badge></div>
          </div></summary>
          <div className="mt-4 space-y-4 border-t border-divider pt-4">
            <DividerList>{entries.map((entry) => <article key={entry.id} className="py-4 first:pt-0 last:pb-0">
              <RecordMetadata><Badge tone="info" className="capitalize">{entry.authorRole}</Badge><span aria-hidden="true">·</span><time dateTime={entry.createdAt}>{new Date(entry.createdAt).toLocaleString("en-AU", { day: "numeric", month: "short", hour: "numeric", minute: "2-digit" })}</time></RecordMetadata>
              <RecordText className="mt-2 max-w-prose">{entry.body}</RecordText>
            </article>)}</DividerList>
            {unread ? <FamilyMessageReceipt threadId={thread.id} /> : null}
            {thread.status === "open" ? <form onSubmit={(event) => void reply(event, thread.id)} className="max-w-prose space-y-4">
              <FormField label="Reply" required><Textarea name="reply" required maxLength={2000} /></FormField>
              <FormActions><Button type="submit"><Send className="size-4" aria-hidden="true" />Record reply</Button><Button variant="ghost" onClick={() => void demo.closeCareCommunication(thread.id).then(() => setNotice("Thread closed.")).catch((error) => setError(message(error)))}>Close thread</Button></FormActions>
            </form> : null}
          </div>
        </Disclosure>;
      })}</DividerList> : <EmptyState className="mt-5 border-t-0" icon={MessageSquareText} title="No messages yet" description="Keep questions and clarifications together in this client record. Start with a subject and a message." action={<Button aria-haspopup="dialog" onClick={(event) => { composeTrigger.current = event.currentTarget; setComposing(true); }}><Plus className="size-4" aria-hidden="true" />Start a message</Button>} />}
      {showReadState && threads.length ? <p className="mt-4 text-xs leading-5 text-text-secondary">Reading a message does not confirm understanding or action.</p> : null}
    </SectionContent>
    {composing ? <NewMessageDialog patientId={patientId} returnFocusRef={composeTrigger} onClose={() => setComposing(false)} onCreated={() => { setComposing(false); setNotice("In-app care communication recorded and audited."); }} /> : null}
  </Section>;
}

function FamilyMessageReceipt({ threadId }: { threadId: string }) {
  const { markCareCommunicationRead } = useDemo();
  const saving = useRef(false);
  const [pending, setPending] = useState(false);
  const [error, setError] = useState("");
  async function markRead() {
    if (saving.current) return;
    saving.current = true; setPending(true); setError("");
    try { await markCareCommunicationRead(threadId); }
    catch { setError("This message could not be marked as read. Please try again."); }
    finally { saving.current = false; setPending(false); }
  }
  return <div>{error ? <p role="alert" className="mb-3 text-sm text-error">{error}</p> : null}<Button variant="secondary" disabled={pending} onClick={() => void markRead()}>{pending ? "Marking as read..." : "Mark as read"}</Button></div>;
}

function NewMessageDialog({ patientId, returnFocusRef, onClose, onCreated }: { patientId: string; returnFocusRef: RefObject<HTMLButtonElement | null>; onClose(): void; onCreated(): void }) {
  const demo = useDemo();
  const formId = useId();
  const [busy, setBusy] = useState(false);
  const saving = useRef(false);
  const [error, setError] = useState("");
  const patient = demo.state.patients.find((item) => item.id === patientId);
  async function create(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (saving.current) return;
    saving.current = true; setBusy(true); setError("");
    const form = event.currentTarget;
    const data = new FormData(form);
    try {
      await demo.createCareCommunication(patientId, String(data.get("type")), String(data.get("subject")), String(data.get("body")));
      form.reset(); onCreated();
    } catch (cause) { setError(message(cause)); }
    finally { saving.current = false; setBusy(false); }
  }
  return <Modal title="New message" context={patient?.givenName} closeLabel="Close new message" initialFocusSelector='[name="subject"]' returnFocusRef={returnFocusRef} busy={busy} onClose={onClose}
    footer={(requestClose) => <FormActions className="pt-0"><Button form={formId} type="submit" disabled={busy}><Send className="size-4" aria-hidden="true" />{busy ? "Recording..." : "Record message"}</Button><Button variant="secondary" disabled={busy} onClick={requestClose}>Cancel</Button></FormActions>}>
    <FormIntro />
    <form id={formId} onSubmit={create} className="mt-5"><fieldset disabled={busy} className="space-y-5">
      <FormField label="Purpose"><Select name="type"><option value="information_request">Information request</option><option value="observation_clarification">Observation clarification</option><option value="care_coordination">Care coordination</option><option value="administrative">Administrative</option></Select></FormField>
      <FormField label="Subject" required><Input name="subject" maxLength={160} required /></FormField>
      <FormField label="Message" required><Textarea name="body" required maxLength={2000} /></FormField>
    </fieldset></form>
    <FeedbackNotice tone="error">{error}</FeedbackNotice>
  </Modal>;
}

export function ResourceLibrary({ patientId, appearance = "divider" }: { patientId: string; appearance?: "card" | "divider" | "page" }) {
  const divider = appearance !== "card";
  const demo = useDemo();
  const { notice, kind: noticeKind, setNotice, setError } = useFeedback();
  const family = demo.user?.role === "family";
  const shares = demo.state.resourceShares.filter((item) => item.patientId === patientId && item.status === "shared");
  const resources = family ? demo.state.clinicalResources.filter((resource) => shares.some((share) => share.resourceId === resource.id)) : demo.state.clinicalResources;
  return <Section className={divider ? "border-0" : undefined}>
    <SectionHeader variant={appearance === "page" ? "page" : "section"} className={divider ? "border-b border-divider pt-0 pb-5" : undefined} heading="Resources" description="Governed links to authoritative general information." icon={<BookOpen />} />
    <SectionContent className={divider ? "pt-5 pb-0" : undefined}>
      <FeedbackNotice tone="info" className="mt-0">Resources are general information, not advice or a patient-specific recommendation. Content is provisional while clinical review remains open.</FeedbackNotice>
      <FeedbackNotice tone={noticeKind}>{notice}</FeedbackNotice>
      {resources.length ? <DividerList className="mt-5 border-y border-divider">{resources.map((resource) => {
        const share = shares.find((item) => item.resourceId === resource.id);
        return <article key={resource.id} className="py-5">
          <div className="flex min-w-0 flex-wrap items-start justify-between gap-3">
            <div className="min-w-0 flex-1 basis-56"><RecordHeading>{resource.title}</RecordHeading><RecordMetadata className="mt-1.5"><Badge tone={resource.reviewStatus === "reviewed" ? "success" : resource.reviewStatus === "in_review" ? "warning" : "neutral"}>Content review: {resource.reviewStatus.replaceAll("_", " ")}</Badge></RecordMetadata></div>
            {share ? <Badge tone="success">{share.completedAt ? "Reviewed by family" : "Shared with family"}</Badge> : null}
          </div>
          <RecordText className="mt-3 max-w-prose">{resource.description}</RecordText>
          <RecordMetadata className="mt-3"><span>Source: {resource.authoritativeSource}</span><span aria-hidden="true">·</span><span>Version {resource.version}</span><span aria-hidden="true">·</span><span className="first-letter:uppercase">{resource.sharingPermission.replaceAll("_", " ")}</span></RecordMetadata>
          <Disclosure className="mt-3 border-t-0 py-0"><summary className="cursor-pointer text-sm font-semibold text-link">Applicability and controls</summary><RecordText className="mt-2 max-w-prose">{resource.applicability}</RecordText>{share?.note ? <RecordText className="mt-2 max-w-prose">Clinician note: {share.note}</RecordText> : null}</Disclosure>
          {share?.completedAt ? <p className="mt-3 text-sm text-success">Family recorded this resource as reviewed on {displayDate(share.completedAt)}.</p> : null}
          <div className="mt-3 flex flex-wrap gap-2">
            <ButtonLink href={resource.authoritativeUrl} target="_blank" rel="noreferrer">Open authoritative source <ExternalLink className="size-4" aria-hidden="true" /></ButtonLink>
            {family && share && !share.completedAt ? <Button variant="secondary" onClick={() => void demo.completeClinicalResourceShare(share.id).then(() => setNotice(`${resource.title} recorded as reviewed.`)).catch((error) => setError(message(error)))}>Mark as reviewed</Button> : null}
            {demo.user?.role === "clinician" && !share ? <Button variant="secondary" onClick={() => void demo.shareClinicalResource(patientId, resource.id).then(() => setNotice(`${resource.title} shared with linked family.`)).catch((error) => setError(message(error)))}>Share with family</Button> : null}
            {demo.user?.role === "clinician" && share ? <Button variant="ghost" onClick={() => void demo.withdrawClinicalResource(patientId, resource.id).then(() => setNotice(`${resource.title} withdrawn from family access.`)).catch((error) => setError(message(error)))}>Withdraw</Button> : null}
          </div>
        </article>;
      })}</DividerList> : <EmptyState className="mt-5 border-t-0" icon={BookOpen} title={family ? "No resources shared yet" : "No resources available"} description={family ? "Resources shared by your care team will appear here. You can ask about a resource in Messages." : "Resources will appear here when they are available in the library. You can then share them with this family."} />}
      <EvidenceInfo explanationKeys={["uc-05-parent-and-teacher-comparisons", "uc-12-personalised-goals"]} label="Why information stays source-linked" />
    </SectionContent>
  </Section>;
}

function message(error: unknown) { return error instanceof Error ? error.message : "The action could not be completed."; }
