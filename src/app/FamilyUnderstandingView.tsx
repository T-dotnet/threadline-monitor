import { ArrowRight, BookOpen, CalendarDays, Clock3, MessageSquarePlus, NotebookPen, ShieldCheck, Sprout } from "lucide-react";
import type { ReactNode } from "react";
import { familyUnderstanding } from "../domain/family-understanding";
import { displayDate } from "../domain/longitudinal";
import { sentenceLabel } from "../domain/story";
import { Button } from "../ui/button";
import { EmptyState, SectionHeading } from "../ui/section";
import { useDemo } from "./use-demo";

function Label({ children }: { children: ReactNode }) { return <p className="family-section-label">{children}</p>; }

export function FamilyPicture({ patientId, onOpenSummary, onAddNote }: { patientId: string; onOpenSummary(): void; onAddNote(): void }) {
  const { state } = useDemo();
  const patient = state.patients.find((item) => item.id === patientId)!;
  const picture = familyUnderstanding(state, patientId);
  return <section className="family-picture" aria-label="The picture so far">
    <svg className="family-picture-rings" aria-hidden="true" viewBox="0 0 340 340"><circle cx="170" cy="170" r="64" /><circle cx="170" cy="170" r="112" /><circle cx="170" cy="170" r="160" /></svg>
    <div className="family-picture-copy"><Label>The picture so far</Label><blockquote>{picture.narrative ? `"${picture.narrative}"` : `Everyday observations and things going well help build ${patient.givenName}'s story. Add what matters to your family, at your own pace.`}</blockquote><p className="family-picture-source">{picture.report ? <><ShieldCheck aria-hidden="true" />Family summary shared {displayDate(picture.report.sharedAt ?? picture.report.createdAt)}</> : <><NotebookPen aria-hidden="true" />Built from what your family shares</>}</p></div>
    <button type="button" className="family-picture-action" onClick={picture.report ? onOpenSummary : onAddNote}><span className="family-picture-action-icon">{picture.report ? <BookOpen aria-hidden="true" /> : <MessageSquarePlus aria-hidden="true" />}</span><span>{picture.report ? "Your summary" : "Add a note"}</span>{" "}<small>{picture.report ? "Read shared summary" : "Something you noticed"}</small><ArrowRight className="size-4" aria-hidden="true" /></button>
  </section>;
}

export function FamilyUnderstandingMeta({ patientId }: { patientId: string }) {
  const { state } = useDemo();
  const { updatedAt } = familyUnderstanding(state, patientId);
  return <span className="family-page-meta">{updatedAt ? <span><Clock3 aria-hidden="true" />Updated {displayDate(updatedAt)}</span> : null}<span><NotebookPen aria-hidden="true" />Family notes and shared summaries</span></span>;
}

export function FamilyUnderstandingView({ patientId, onOpenSummary, onAddNote, onOpenStory, onOpenPriorities }: { patientId: string; onOpenSummary(): void; onAddNote(): void; onOpenStory(): void; onOpenPriorities(): void }) {
  const { state } = useDemo();
  const patient = state.patients.find((item) => item.id === patientId)!;
  const picture = familyUnderstanding(state, patientId);
  const images = ["strength-creativity.jpg", "strength-rhythm.jpeg", "strength-flow.jpeg"];
  return <div className="family-understanding">
    <FamilyPicture patientId={patientId} onOpenSummary={onOpenSummary} onAddNote={onAddNote} />
    <section className="family-editorial-section" aria-labelledby="family-strengths-title"><Label>What's going well</Label><SectionHeading id="family-strengths-title">Strengths to build on.</SectionHeading><p className="family-section-description">The moments, interests and qualities your family has noticed in {patient.givenName}.</p>
      {picture.strengths.length ? <div className="family-strength-grid">{picture.strengths.slice(0, 3).map((item, index) => <article className="family-strength-card" key={item.id}><img src={`/images/family/${images[index]}`} alt="" loading="lazy" /><div><Label>{item.category === "strength" ? "Something going well" : sentenceLabel(item.category)}</Label><h3>{item.reflection}</h3><p className="family-record-source">{sentenceLabel(item.informant)} report · <time dateTime={item.observedOn}>{displayDate(item.observedOn)}</time></p><Button variant="ghost" onClick={onOpenStory}>Explore in story<ArrowRight className="size-4" aria-hidden="true" /></Button></div></article>)}</div> : <EmptyState className="mt-8" icon={Sprout} title="Every strength starts with something you notice" description="Add a moment that went well, an interest or something your child enjoys. Your family's own words will appear here." action={<Button variant="secondary" onClick={onAddNote}>Add something going well</Button>} />}
    </section>
    <section className="family-editorial-section" aria-labelledby="family-noticing-title"><Label>What you're seeing</Label><SectionHeading id="family-noticing-title">In your family's own words.</SectionHeading><p className="family-section-description">Everyday observations, with their dates and sources kept alongside them.</p>
      {picture.observations.length ? <div className="family-observation-list">{picture.observations.slice(0, 3).map((item) => <article key={item.id}><div className="family-observation-date"><CalendarDays aria-hidden="true" /><time dateTime={item.observationDate}>{displayDate(item.observationDate)}</time></div><p>{item.observation}</p><span className="family-source-chip">Your family</span></article>)}</div> : <EmptyState className="mt-8" icon={NotebookPen} title="Room for the everyday moments" description="A short note can help you remember what happened and what you want to discuss with your care team." action={<Button variant="secondary" onClick={onAddNote}>Add a note</Button>} />}
    </section>
    <div className="family-values-grid"><section><ShieldCheck aria-hidden="true" /><SectionHeading level={3}>Shared with care.</SectionHeading><p>Only approved summaries shared with your family appear here. Original dates and sources stay with your record.</p></section><section><NotebookPen aria-hidden="true" /><SectionHeading level={3}>Your voice stays part of the story.</SectionHeading><p>Your observations sit alongside shared information. They keep your family's own words, without adding an interpretation.</p></section></div>
    <section className="family-diary-prompt"><div><Label>Something new to add?</Label><SectionHeading>A small note can keep the picture growing.</SectionHeading><p>Keep a moment, a question or something that has changed for {patient.givenName}.</p></div><div className="flex flex-wrap gap-3"><Button onClick={onAddNote}><MessageSquarePlus className="size-4" aria-hidden="true" />Add a note</Button><Button variant="ghost" onClick={onOpenStory}>Open story<ArrowRight className="size-4" aria-hidden="true" /></Button></div></section>
    <footer className="family-page-footer"><p>Start with what matters to your family.</p><Button onClick={onOpenPriorities}>See your priorities<ArrowRight className="size-4" aria-hidden="true" /></Button></footer>
  </div>;
}
