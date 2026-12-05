import { clinicianMessageInbox } from "../domain/message-inbox";
import { ArrowUpRight, MessageSquareText, Send } from "lucide-react";
import { useId, useRef, useState, type FormEvent, type RefObject } from "react";
import { Badge } from "../ui/badge";
import { Button } from "../ui/button";
import { FormActions, FormField } from "../ui/form";
import { Select, Textarea } from "../ui/input";
import { Modal } from "../ui/modal";
import { RecordHeading, RecordMetadata, RecordText } from "../ui/record-timeline";
import { DividerList, EmptyState, Section, SectionContent, SectionHeading, PageHeader } from "../ui/section";
import { FeedbackNotice } from "../ui/save-feedback";
import { displayDate } from "../domain/longitudinal";
import { useDemo } from "./use-demo";
import { NewMessageDialog } from "./FamilyClinicianPanels";

export function ClinicianMessages({ patientId }: { patientId?: string } = {}) {
  const { state, store, user } = useDemo();
  const [composingPatientId, setComposingPatientId] = useState<string | null>(null);
  const [choosingClient, setChoosingClient] = useState(false);
  const [recipientId, setRecipientId] = useState("");
  const [selected, setSelected] = useState<string | null>(null);
  const [notice, setNotice] = useState("");
  const composeTrigger = useRef<HTMLButtonElement>(null);
  const conversationTrigger = useRef<HTMLButtonElement>(null);
  const patients = user ? store.accessiblePatients(state, user).filter((patient) => !patientId || patient.id === patientId) : [];
  const threads = user ? clinicianMessageInbox(state, user.id, patients) : [];
  const selectedItem = threads.find((item) => item.thread.id === selected);
  function startMessage() {
    if (patientId && patients.some((patient) => patient.id === patientId)) setComposingPatientId(patientId);
    else { setRecipientId(""); setChoosingClient(true); }
  }
  const messageHeader = <PageHeader title="Messages" level={patientId ? 2 : 1} description={patientId ? "Questions and clarifications shared with this client’s family." : "Conversations with families across all your clients."} actions={<Button ref={composeTrigger} variant={patientId ? "secondary" : "brand"} aria-haspopup="dialog" disabled={!patients.length} onClick={startMessage}>New message</Button>} />;
  return <Section className={`clinician-message-page border-0${patientId ? "" : " clinician-message-inbox"}`}>
    {patientId ? <header className="flex flex-wrap items-center justify-between gap-3"><div><SectionHeading>Messages</SectionHeading><p className="mt-2 text-sm text-text-secondary">Questions and clarifications shared with this client’s family.</p></div><Button ref={composeTrigger} variant="secondary" aria-haspopup="dialog" disabled={!patients.length} onClick={startMessage}>New message</Button></header> : messageHeader}
    <SectionContent variant="divided">
      <FeedbackNotice tone="warning" className="mt-0"><strong>Not for urgent help.</strong> This area is not continuously monitored, does not triage messages, and does not send anything outside Threadline.</FeedbackNotice>
      <FeedbackNotice tone="success">{notice}</FeedbackNotice>
      {threads.length ? <DividerList className="mt-5 border-y border-divider">{threads.map(({ thread, patient, entries, unread }) => {
        const latest = entries.at(-1)?.createdAt;
        return <article key={thread.id} className="clinician-message-row">
          <div>{!patientId ? <p className="mb-1 text-sm font-semibold text-text-secondary">{patient.givenName}</p> : null}<RecordHeading>{thread.subject}</RecordHeading><RecordMetadata className="mt-1.5"><Badge tone="info" className="capitalize">{thread.communicationType.replaceAll("_", " ")}</Badge><span>· {entries.length} {entries.length === 1 ? "entry" : "entries"}</span>{latest ? <><span aria-hidden="true">·</span><time dateTime={latest}>{displayDate(latest)}</time></> : null}</RecordMetadata></div>
          <div className="flex items-center gap-3">{unread ? <Badge tone="warning">Unread</Badge> : null}{thread.status !== "open" ? <Badge tone="neutral" className="capitalize">{thread.status}</Badge> : null}<Button variant="ghost" className="clinician-message-open" aria-label={`Open conversation: ${thread.subject}`} aria-haspopup="dialog" onClick={(event) => { conversationTrigger.current = event.currentTarget; setSelected(thread.id); }}><ArrowUpRight className="size-4" aria-hidden="true" /></Button></div>
        </article>;
      })}</DividerList> : <EmptyState className="mt-5 border-t-0" icon={MessageSquareText} title="No messages yet" description={patientId ? "Keep questions and clarifications together in this client record." : "Messages for your accessible clients will appear here."} action={<Button ref={composeTrigger} disabled={!patients.length} onClick={startMessage}>Start a message</Button>} />}
      {threads.length ? <p className="mt-4 text-xs leading-5 text-text-secondary">Reading a message does not confirm understanding or action.</p> : null}
    </SectionContent>
    {choosingClient ? <Modal title="Choose a client" closeLabel="Close client selection" returnFocusRef={composeTrigger} dirty={false} onClose={() => setChoosingClient(false)} footer={(requestClose) => <FormActions><Button variant="secondary" onClick={requestClose}>Cancel</Button><Button disabled={!patients.some((patient) => patient.id === recipientId)} onClick={() => { setChoosingClient(false); setComposingPatientId(recipientId); }}>Continue</Button></FormActions>}><FormField label="Client" required><Select value={recipientId} onChange={(event) => setRecipientId(event.target.value)}><option value="" disabled>Choose a client</option>{patients.map((patient) => <option key={patient.id} value={patient.id}>{patient.givenName}</option>)}</Select></FormField></Modal> : null}
    {selectedItem ? <Conversation key={selectedItem.thread.id} patientId={selectedItem.patient.id} threadId={selectedItem.thread.id} unread={selectedItem.unread} returnFocusRef={conversationTrigger} onClose={() => setSelected(null)} /> : null}
    {composingPatientId && patients.some((patient) => patient.id === composingPatientId) ? <NewMessageDialog patientId={composingPatientId} returnFocusRef={composeTrigger} onClose={() => setComposingPatientId(null)} onCreated={() => { setComposingPatientId(null); setNotice("Message saved to this care conversation."); }} /> : null}
  </Section>;
}

function Conversation({ patientId, threadId, returnFocusRef, onClose, unread }: { unread: boolean; patientId: string; threadId: string; returnFocusRef: RefObject<HTMLButtonElement | null>; onClose(): void }) {
  const demo = useDemo();
  const thread = demo.state.careCommunicationThreads.find((item) => item.id === threadId && item.patientId === patientId);
  const entries = demo.state.careCommunicationEntries.filter((entry) => entry.threadId === threadId && (!entry.patientId || entry.patientId === patientId)).sort((a,b) => a.createdAt.localeCompare(b.createdAt) || a.id.localeCompare(b.id));
  const patient = demo.state.patients.find((item) => item.id === patientId);
  const [busy, setBusy] = useState(false);
  const saving = useRef(false);
  const formId = useId();
  const [error, setError] = useState("");
  const [reply, setReply] = useState("");
  async function save(event: FormEvent<HTMLFormElement>) {
    event.preventDefault(); if (saving.current) return;
    saving.current = true; setBusy(true); setError("");
    try { await demo.replyCareCommunication(threadId, reply); setReply(""); }
    catch (cause) { setError(cause instanceof Error ? cause.message : "Your reply could not be saved. Your text is still here."); }
    finally { saving.current = false; setBusy(false); }
  }
  async function closeThread() {
    if (saving.current) return;
    if (reply.trim() && !window.confirm("Discard your unsaved reply and close this conversation?")) return;
    saving.current = true; setBusy(true); setError("");
    try { await demo.closeCareCommunication(threadId); setReply(""); }
    catch (cause) { setError(cause instanceof Error ? cause.message : "The conversation could not be closed."); }
    finally { saving.current = false; setBusy(false); }
  }
  async function markRead() {
    if (saving.current) return;
    saving.current = true; setBusy(true); setError("");
    try { await demo.markCareCommunicationRead(threadId); }
    catch (cause) { setError(cause instanceof Error ? cause.message : "Unable to mark this conversation as read."); }
    finally { saving.current = false; setBusy(false); }
  }
  if (!thread) return null;
  return <Modal title={thread.subject} context={patient?.givenName} description="Messages stay in this client’s record and are visible to their family and connected care team." closeLabel="Close conversation" busy={busy} dirty={Boolean(reply.trim())} returnFocusRef={returnFocusRef} onClose={onClose} footer={(requestClose) => <FormActions className="justify-end pt-0"><Button variant="ghost" disabled={busy} onClick={requestClose}>Close</Button>{thread.status === "open" ? <><Button variant="ghost" disabled={busy} onClick={() => void closeThread()}>Close thread</Button><Button variant="secondary" type="submit" form={formId} disabled={busy || !reply.trim()}><Send className="size-4" aria-hidden="true" />{busy ? "Saving..." : "Record reply"}</Button></> : null}</FormActions>}>
    <div className="clinician-conversation-context"><span className="capitalize text-xs text-text-secondary">{thread.communicationType.replaceAll("_", " ")}</span><span className="flex gap-2">{unread ? <Badge tone="warning">Unread</Badge> : null}{thread.status !== "open" ? <Badge tone="neutral" className="capitalize">{thread.status}</Badge> : null}</span></div>
    <DividerList>{entries.map((entry) => <article key={entry.id} className="clinician-conversation-entry">
      <header className="clinician-conversation-entry-header"><div><RecordHeading>{demo.state.users.find((user) => user.id === entry.authorId)?.displayName ?? entry.authorRole}</RecordHeading><p className="mt-1 text-xs capitalize text-text-secondary">{entry.authorRole}</p></div><time className="text-xs text-text-secondary" dateTime={entry.createdAt}>{new Date(entry.createdAt).toLocaleString("en-AU", { day: "numeric", month: "short", year: "numeric", hour: "numeric", minute: "2-digit" })}</time></header>
      <RecordText className="mt-4 max-w-prose">{entry.body}</RecordText>
    </article>)}</DividerList>
    {unread ? <Button className="mt-5" variant="secondary" disabled={busy} onClick={() => void markRead()}>Mark as read</Button> : null}
    {thread.status === "open" ? <form id={formId} className="clinician-conversation-reply mt-6 border-t border-divider pt-6" onSubmit={(event) => void save(event)}><fieldset disabled={busy} className="space-y-4"><FormField label="Reply" required><Textarea name="reply" placeholder="Share an update or ask a question..." className="min-h-32" required maxLength={2000} value={reply} onChange={(event) => setReply(event.target.value)} /></FormField><div className="flex flex-wrap justify-between gap-2 text-xs text-text-secondary"><span>Your reply stays in this conversation.</span><span>{reply.length.toLocaleString("en-AU")} / 2,000 characters</span></div></fieldset></form> : null}
    <p className="mt-5 text-xs leading-5 text-text-secondary">Reading a message does not confirm understanding or action.</p>
    {error ? <p role="alert" className="mt-3 text-sm text-error">{error}</p> : null}
  </Modal>;
}
