import { CheckCircle2, ChevronRight, MessageSquarePlus } from "lucide-react";
import { useContext, useEffect, useRef, useState } from "react";
import { familySharedReports } from "../domain/family-understanding";
import { authoritativeNextReviewDate } from "../domain/thread-chapters";
import { displayDate } from "../domain/longitudinal";
import { familyVisibleActions, familyVisibleRequests, storyDevelopments } from "../domain/story";
import { Badge } from "../ui/badge";
import { Button } from "../ui/button";
import { Select } from "../ui/input";
import { Disclosure } from "../ui/disclosure";
import { EmptyState, PageContainer, PageHeader, SectionHeading } from "../ui/section";
import { SectionNavigation } from "../ui/section-navigation";
import { RecordHeading, RecordMetadata } from "../ui/record-timeline";
import { GoalExperience } from "./GoalExperience";
import { FamilyObservationForm } from "./StoryRecord";
import { FamilyLayoutContext } from "./FamilyWorkspaceShell";
import { FamilyPicture, FamilyUnderstandingMeta, FamilyUnderstandingView } from "./FamilyUnderstandingView";
import { familyLocation, familySection, type FamilySection } from "./family-navigation";
import { FamilySharedSummaries } from "./FamilyStoryView";
import { FamilyStoryView, FamilyContributionList } from "./FamilyStoryView";
import { FamilySharingWorkspace } from "./FamilySharingWorkspace";
import { FamilyQuestionnairesView } from "./FamilyQuestionnairesView";
import { homeLocation, locationHref, type AppLocation, type SharingSection } from "./app-navigation";
import { useDemo } from "./use-demo";

export type FamilyHomeProps = {
  onOpenPatient(patientId: string, panel?: "story" | "evidence" | "sharing"): void;
  onOpenQuestionnaire?(patientId: string, requestId: string): void;
  onOpenThread?(): void;
  location?: AppLocation;
  onLocationChange?(next: AppLocation): void;
};
const familyNavigation = [
  { value: "home", label: "Overview" },
  { value: "story", label: "Story" },
  { value: "questionnaires", label: "Questionnaires" },
  { value: "sharing", label: "Sharing" },
] as const;


export function ThreadlineFamilyHome({ onOpenPatient, onOpenQuestionnaire, location, onLocationChange }: FamilyHomeProps) {
  const demo = useDemo();
  const inFamilyShell = useContext(FamilyLayoutContext);
  const [selectedPatientId, setSelectedPatientId] = useState<string | null>(null);
  const [localSection, setLocalSection] = useState<FamilySection>("home");
  const [localSharingSection, setLocalSharingSection] = useState<SharingSection>("messages");
  const [noteOpen, setNoteOpen] = useState(false);
  const [summaryId, setSummaryId] = useState<string | null>(null);
  const content = useRef<HTMLDivElement>(null);
  const section: FamilySection = location ? familySection(location) : localSection;
  const routedPatientId = location?.patientId ?? selectedPatientId ?? (demo.user ? demo.store.accessiblePatients(demo.state, demo.user)[0]?.id : undefined);
  useEffect(() => { setNoteOpen(false); setSummaryId(null); }, [routedPatientId]);
  const previousSection = useRef(section);
  useEffect(() => {
    if (onLocationChange && previousSection.current !== section && !(section === "story" && summaryId)) {
      const heading = content.current?.querySelector<HTMLElement>("h2");
      if (heading) { heading.tabIndex = -1; heading.focus({ preventScroll: true }); }
      if (window.scrollY) window.scrollTo({ top: 0 });
    }
    previousSection.current = section;
  }, [section, onLocationChange, summaryId]);
  const user = demo.user;
  if (!user) return null;
  const patients = demo.store.accessiblePatients(demo.state, user);
  const patient = patients.find((item) => item.id === (location?.patientId ?? selectedPatientId)) ?? patients[0];
  if (!patient) return <PageContainer><PageHeader title="Begin with what matters today." /><EmptyState icon={MessageSquarePlus} title="No family record is connected yet" description="A child's record will appear here after you accept a patient invitation. Ask your care team for an invitation if you are expecting access." /></PageContainer>;

  const relationship = demo.state.relationships.find((item) => item.patientId === patient.id && item.status === "active" && ["lead_clinician", "clinician"].includes(item.role));
  const hasDraft = (requestId: string) => demo.state.measurementSessions.some((item) => item.patientId === patient.id && item.requestId === requestId && item.contributorId === user.id && ["draft", "in_progress"].includes(item.status));
  const requests = familyVisibleRequests(demo.state.measurementRequests, patient.id).sort((a, b) => Number(hasDraft(b.id)) - Number(hasDraft(a.id)) || (a.dueDate ?? "9999").localeCompare(b.dueDate ?? "9999") || a.id.localeCompare(b.id));
  const actions = familyVisibleActions(demo.state.actions, patient.id);
  const messages = demo.state.careCommunicationThreads.filter((item) => item.patientId === patient.id && item.status === "open").map((thread) => {
    const entries = demo.state.careCommunicationEntries.filter((entry) => entry.threadId === thread.id).sort((a, b) => a.createdAt.localeCompare(b.createdAt) || a.id.localeCompare(b.id));
    const latestReceived = entries.filter((entry) => entry.authorId !== user.id).at(-1);
    const receipt = (demo.state.messageReadReceipts ?? []).find((item) => item.threadId === thread.id && item.userId === user.id);
    return { thread, entries, unread: Boolean(latestReceived && (!receipt || receipt.readThroughAt < latestReceived.createdAt)) };
  }).sort((a, b) => (b.entries.at(-1)?.createdAt ?? "").localeCompare(a.entries.at(-1)?.createdAt ?? ""));
  const unreadCount = messages.filter((item) => item.unread).length;
  const sharedReport = familySharedReports(demo.state, patient.id)[0];
  const nextReview = authoritativeNextReviewDate(patient);
  const taskCount = requests.length + actions.length;
  const latestContributions = storyDevelopments(demo.state, patient.id, "family").filter((item) => ["observation", "strength", "life"].includes(item.kind)).slice(0, 3);
  const sharingSection = location?.sharingSection ?? localSharingSection;
  function destination(next: FamilySection, sharing: SharingSection = "messages"): AppLocation {
    if (inFamilyShell) return { ...familyLocation(patient.id, next), ...(next === "sharing" ? { sharingSection: sharing } : {}) };
    return next === "home" ? { ...homeLocation } : { ...homeLocation, patientId: patient.id, family: true, panel: next === "questionnaires" ? "evidence" : next === "sharing" ? "sharing" : "story", ...(next === "sharing" ? { sharingSection: sharing } : {}) };
  }
  function navigate(next: FamilySection, sharing: SharingSection = "messages") {
    setSummaryId(null);
    if (onLocationChange) onLocationChange(destination(next, sharing));
    else { setLocalSection(next); setLocalSharingSection(sharing); }
  }
  function openSummary() { navigate("story"); setSummaryId(sharedReport?.id ?? null); }
  const navigation = familyNavigation.map((item) => ({ ...item, ...(onLocationChange ? { href: locationHref(destination(item.value)) } : {}), ...(item.value === "sharing" && unreadCount ? { badge: <Badge tone="warning" aria-label={`${unreadCount} unread ${unreadCount === 1 ? "message" : "messages"}`}>{unreadCount}</Badge> } : {}) }));

  return <PageContainer className="family-home">
    <PageHeader
      title={section === "understanding" ? `A clear picture of how ${patient.givenName} is doing.` : section === "priorities" ? "What matters most to your family." : section === "reviews" ? "A moment to look back, and ahead." : section === "story" && inFamilyShell ? `The story of ${patient.givenName}, so far.` : section === "questionnaires" && inFamilyShell ? "A little time. A clearer picture." : section === "sharing" && inFamilyShell ? "Keep everyone on the same page." : `${patient.givenName}'s Thread`}
      context={inFamilyShell ? `${section === "home" ? "Your family workspace" : section === "understanding" ? "Understanding · What's happening" : section === "priorities" ? "Priorities · What matters" : section === "reviews" ? "Reviews · Together with your care team" : section === "story" ? "Story · The everyday moments" : section === "questionnaires" ? "Questionnaires · Your perspective" : "Sharing · Your connected care"}` : undefined}
      description={section === "understanding" ? <FamilyUnderstandingMeta patientId={patient.id} /> : <>Age {patient.age} · {relationship ? `Connected with ${relationship.displayName}` : "Independent family monitoring"}</>}
      actions={<>
        {!inFamilyShell && patients.length > 1 ? <label className="min-w-40 text-sm text-heading">Child<Select className="mt-2" value={patient.id} onChange={(event) => { setSelectedPatientId(event.target.value); setLocalSection("home"); setNoteOpen(false); setSummaryId(null); if (onLocationChange) onLocationChange({ ...homeLocation }); }}>{patients.map((item) => <option key={item.id} value={item.id}>{item.givenName}</option>)}</Select></label> : null}
        {!noteOpen && (!inFamilyShell || section !== "understanding") ? <Button variant={taskCount ? "secondary" : "brand"} aria-expanded={false} aria-controls="family-note-composer" onClick={() => setNoteOpen(true)}><MessageSquarePlus className="h-4 w-4" aria-hidden="true" />Add a note</Button> : null}
      </>}
    />
    <div id="family-note-composer" key={`note-${patient.id}`} className={noteOpen ? "mb-8 max-w-2xl border-t border-divider pt-6" : undefined}>
      {noteOpen ? <div className="mb-5"><h2 className="font-serif text-2xl text-heading">Add a note</h2><p className="mt-2 text-sm leading-6 text-text-secondary">Record something you noticed or something going well.</p></div> : null}
      <FamilyObservationForm patientId={patient.id} childName={patient.givenName} embedded open={noteOpen} onOpenChange={setNoteOpen} />
    </div>
    {!inFamilyShell ? <nav aria-label="Family navigation" className="family-bottom-navigation">
      <SectionNavigation<FamilySection> id="family-sections" label="Family views" items={navigation} value={section} onChange={navigate} mode={onLocationChange ? "links" : "tabs"} panelId="family-content" />
    </nav> : null}
    <div ref={content} id="family-content" role={onLocationChange ? "region" : "tabpanel"} aria-label={onLocationChange ? familyNavigation.find((item) => item.value === section)?.label ?? section : undefined} aria-labelledby={onLocationChange ? undefined : `family-sections-${section}`} key={patient.id} className={inFamilyShell ? "family-page-content" : "mt-6 md:mt-8"}>
      {inFamilyShell && section === "home" ? <FamilyPicture patientId={patient.id} onOpenSummary={openSummary} onAddNote={() => setNoteOpen(true)} /> : null}
      {section === "understanding" ? <FamilyUnderstandingView patientId={patient.id} onOpenSummary={openSummary} onAddNote={() => setNoteOpen(true)} onOpenStory={() => navigate("story")} onOpenPriorities={() => navigate("priorities")} /> : null}
      {section === "priorities" ? <section className="family-editorial-section family-priorities" aria-label="Your family priorities"><p className="family-section-description">The goals you are working towards, with updates recorded in your family's own words.</p><GoalExperience key={patient.id} patientId={patient.id} appearance="overview" /></section> : null}
      {section === "reviews" ? <section className="family-editorial-section family-reviews" aria-label="Your family reviews"><p className="family-section-description">Approved summaries shared by your care team, and the next review when one is scheduled.</p>{nextReview ? <p className="family-next-review">Next review on {displayDate(nextReview)}</p> : null}{sharedReport ? <FamilySharedSummaries patientId={patient.id} openId={null} /> : <EmptyState title="Your shared summaries will appear here" description="When your care team shares an approved summary, you can read it here and download a copy." />}</section> : null}
      {section === "home" ? <div className="family-overview-layout">
        <section aria-labelledby="family-today" className="family-overview-tasks min-w-0">
          <header className="flex flex-wrap items-start justify-between gap-3 pb-5"><div><h2 id="family-today" className="font-serif text-2xl text-heading">To do</h2><p className="mt-2 text-sm leading-6 text-text-secondary">{taskCount ? `${taskCount} ${taskCount === 1 ? "thing" : "things"} to do for ${patient.givenName}.` : "You can add an update whenever something changes."}</p></div><Button variant="ghost" className="-mr-3" onClick={() => navigate("questionnaires")}>All questionnaires<ChevronRight className="size-4" aria-hidden="true" /></Button></header>
          {taskCount ? <ul aria-label="Your tasks" className="divide-y divide-divider border-y border-divider">
            {requests.map((request, index) => <li key={request.id} className="grid min-w-0 items-start gap-3 py-5 sm:grid-cols-[minmax(0,1fr)_auto] sm:gap-5">
              <div className="min-w-0">
                <div className="flex flex-wrap items-start gap-2"><RecordHeading className="flex-1 basis-48">{request.displayName}</RecordHeading>{hasDraft(request.id) ? <Badge tone="warning">In progress</Badge> : request.status === "overdue" ? <Badge tone="warning">Overdue</Badge> : null}</div>
                <RecordMetadata className="mt-2"><span>Questionnaire</span><span aria-hidden="true">·</span>{request.dueDate ? <time dateTime={request.dueDate}>Due {displayDate(request.dueDate)}</time> : <span>{request.dueLabel}</span>}</RecordMetadata>
                {hasDraft(request.id) ? <p className="mt-2 text-sm leading-6 text-text-secondary">Pick up from your saved answers.</p> : null}
              </div>
              <Button className="justify-self-start sm:min-w-28 sm:justify-self-end" variant={index === 0 ? "brand" : "secondary"} aria-label={`${hasDraft(request.id) ? "Continue" : "Open"} ${request.displayName}`} onClick={() => onOpenQuestionnaire ? onOpenQuestionnaire(patient.id, request.id) : onOpenPatient(patient.id, "evidence")}>{hasDraft(request.id) ? "Continue" : "Open questionnaire"}</Button>
            </li>)}
            {actions.map((action) => <li key={action.id} className="grid min-w-0 items-start gap-3 py-5 sm:grid-cols-[minmax(0,1fr)_auto] sm:gap-5">
              <div className="min-w-0"><RecordHeading>{action.title}</RecordHeading>{action.dueLabel ? <RecordMetadata className="mt-2">{action.dueLabel}</RecordMetadata> : null}<p className="mt-2 max-w-prose text-sm leading-6 text-text-secondary">{action.detail}</p></div>
              <Button variant="secondary" className="justify-self-start sm:min-w-28 sm:justify-self-end" onClick={() => navigate("story")}>Open story</Button>
            </li>)}
          </ul> : <EmptyState icon={CheckCircle2} title="Nothing needs your attention today" description="New questionnaires and tasks will appear here. You can still record something you noticed or something going well." action={!noteOpen ? <Button onClick={() => setNoteOpen(true)}><MessageSquarePlus className="size-4" aria-hidden="true" />Add an update</Button> : undefined} />}
          <section aria-labelledby="family-recent" className="mt-8">
            <header className="flex flex-wrap items-center justify-between gap-3"><SectionHeading id="family-recent">Recent updates</SectionHeading><Button variant="ghost" className="-mr-3" onClick={() => navigate("story")}>View story<ChevronRight className="size-4" aria-hidden="true" /></Button></header>
            {latestContributions.length ? <FamilyContributionList items={latestContributions} label="Recent updates" /> : <EmptyState compact icon={MessageSquarePlus} title="Start with something you noticed" description="Your everyday observations and things going well will appear here with their dates and sources." />}
          </section>
        </section>

        <aside aria-label="Care team and goals" className="family-overview-support min-w-0 space-y-8">
          <section aria-labelledby="family-next">
            <header className="pb-5"><h2 id="family-next" className="font-serif text-2xl text-heading">What comes next</h2></header>
            <div className="border-t border-divider pt-5"><p className="font-semibold leading-6 text-heading">{nextReview ? `Next review on ${displayDate(nextReview)}` : relationship ? "Your care team has not recorded a next review date." : "Connect with a care team when you are ready."}</p><p className="mt-3 text-sm leading-6 text-text-secondary">{sharedReport ? `A family summary was shared on ${displayDate(sharedReport.sharedAt ?? sharedReport.approvedAt ?? sharedReport.createdAt)}.` : "No approved family summary has been shared with you."}</p>{sharedReport ? <Button className="mt-4" variant="secondary" onClick={openSummary}>Open shared summary</Button> : null}</div>
          </section>
          <section aria-labelledby="family-inbox" className="border-t border-divider pt-6"><SectionHeading id="family-inbox">Messages</SectionHeading>{messages.length ? <><p className="mt-3 font-semibold leading-6 text-heading">{unreadCount ? `${unreadCount} unread ${unreadCount === 1 ? "message" : "messages"}` : "You're up to date"}</p><p className="mt-2 text-sm leading-6 text-text-secondary">{messages[0].thread.subject}</p><Button className="mt-3 -ml-3" variant="ghost" onClick={() => navigate("sharing", "messages")}>{unreadCount ? "Read messages" : "Open messages"}<ChevronRight className="size-4" aria-hidden="true" /></Button></> : <><p className="mt-3 text-sm leading-6 text-text-secondary">No messages yet. Keep questions and clarifications together with your care team.</p><Button className="mt-3 -ml-3" variant="ghost" onClick={() => navigate("sharing", "messages")}>Open messages<ChevronRight className="size-4" aria-hidden="true" /></Button></>}</section>
          <GoalExperience key={patient.id} patientId={patient.id} compact appearance="overview" />
        </aside>

      </div> : null}
      {section === "story" ? <FamilyStoryView key={patient.id} patientId={patient.id} summaryId={summaryId} onAddNote={() => setNoteOpen(true)} /> : null}
      {section === "questionnaires" ? <FamilyQuestionnairesView key={patient.id} patientId={patient.id} requestId={location?.requestId} section={location ? location.evidenceSection === "history" ? "history" : "requests" : undefined} onSectionChange={onLocationChange ? (evidenceSection) => onLocationChange({ ...destination("questionnaires"), evidenceSection: evidenceSection === "history" ? "history" : undefined }) : undefined} onShowAll={() => navigate("questionnaires")} onOpenRequest={(requestId) => onOpenQuestionnaire ? onOpenQuestionnaire(patient.id, requestId) : onOpenPatient(patient.id, "evidence")} /> : null}
      {section === "sharing" ? <FamilySharingWorkspace key={patient.id} patientId={patient.id} section={sharingSection} onChange={(next) => navigate("sharing", next)} href={(next) => locationHref(destination("sharing", next))} /> : null}
    </div>
    <Disclosure className="mt-10" aria-label="Help and safety"><summary>Help and safety</summary><p className="mt-3 max-w-prose text-sm leading-7 text-text-secondary">Threadline is not an emergency service and entries are not continuously monitored. Contact your treating clinician or GP if you have concerns, or call 000 in an emergency.</p><Button className="mt-3 -ml-3" variant="ghost" onClick={() => navigate("sharing", "permissions")}>Sharing and connections<ChevronRight className="size-4" aria-hidden="true" /></Button></Disclosure>
  </PageContainer>;
}
