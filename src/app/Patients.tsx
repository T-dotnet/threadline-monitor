import { RecordListControls, RecordSearchField, RecordFilterField } from "../ui/record-list-controls";
import { DividerList, PageHeader, PageContainer, EmptyState } from "../ui/section";
import { ArrowRight, Plus, Search, Users } from "lucide-react";
import { useEffect, useId, useRef, useState, type FormEvent, type RefObject } from "react";
import { useDemo } from "./use-demo";
import { Badge } from "../ui/badge";
import { Button } from "../ui/button";
import { FormActions, FormField, FormIntro } from "../ui/form";
import { Input } from "../ui/input";
import { Modal } from "../ui/modal";
import { isOpenRequest } from "../domain/collection";

export type ClientListView = { query: string; filter: "all" | "open"; sort: "name" | "review" };

export function Patients({ onOpenPatient, view, onViewChange }: { onOpenPatient(patientId: string): void; view?: ClientListView; onViewChange?(view: ClientListView): void }) {
  const { state, store, user } = useDemo();
  const [showForm, setShowForm] = useState(false);
  const addPatientTrigger = useRef<HTMLButtonElement>(null);
  const [localView, setLocalView] = useState<ClientListView>({ query: "", filter: "all", sort: "name" });
  const listView = view ?? localView;
  const updateView = (next: Partial<ClientListView>) => (onViewChange ?? setLocalView)({ ...listView, ...next });
  if (!user) return null;
  const patients = store.accessiblePatients(state, user);
  const openCount = (id: string) => state.measurementRequests.filter((request) => request.patientId === id && isOpenRequest(request)).length;
  const filtered = patients.filter((patient) => patient.givenName.toLocaleLowerCase("en-AU").includes(listView.query.trim().toLocaleLowerCase("en-AU")) && (listView.filter === "all" || openCount(patient.id) > 0)).sort((a, b) => (listView.sort === "review" ? (a.nextReviewDate ?? "9999").localeCompare(b.nextReviewDate ?? "9999") : 0) || a.givenName.localeCompare(b.givenName) || a.id.localeCompare(b.id));
  return (
    <PageContainer className="clinician-clients">
      <PageHeader title="Clients" description="Only clients with an active care relationship are shown." actions={<Button ref={addPatientTrigger} onClick={() => setShowForm(true)}><Plus className="h-4 w-4" aria-hidden="true" /> Add client</Button>} />

      {showForm ? <AddPatientModal onClose={() => setShowForm(false)} returnFocusRef={addPatientTrigger} /> : null}

      <RecordListControls filterTitle="Filter clients" label="Search and filter clients" layout="clients">
        <RecordSearchField label="Search clients" placeholder="Search by name" value={listView.query} onChange={(query) => updateView({ query })} />
        <RecordFilterField label="Show" value={listView.filter} onChange={(filter) => updateView({ filter: filter as ClientListView["filter"] })} options={[{ value: "all", label: "All clients" }, { value: "open", label: "Open requests" }]} />
        <RecordFilterField label="Sort by" value={listView.sort} onChange={(sort) => updateView({ sort: sort as ClientListView["sort"] })} options={[{ value: "name", label: "Name" }, { value: "review", label: "Next review" }]} />
      </RecordListControls>
      <p role="status" className="mt-5 text-sm text-text-secondary">{filtered.length} of {patients.length} clients</p>
      <DividerList className="clinician-client-list mt-3 border-y border-divider">
        {filtered.map((patient) => <button key={patient.id} type="button" onClick={() => onOpenPatient(patient.id)} className="clinician-client-row flex min-h-20 w-full flex-wrap items-center justify-between gap-3 py-4 text-left hover:bg-primary-light">
          <span className="clinician-client-identity flex min-w-0 items-center gap-3"><span className="clinician-client-avatar" aria-hidden="true">{patient.givenName.slice(0, 1)}</span><span><span className="block font-semibold text-heading">{patient.givenName}</span><span className="mt-1 block text-sm text-text-secondary">Age {patient.age}</span></span></span>
          <span className="flex min-w-0 flex-wrap items-center gap-x-4 gap-y-2">{openCount(patient.id) > 0 ? <Badge tone="info">{openCount(patient.id)} open requests</Badge> : null}<span className="inline-flex items-center gap-2 text-sm font-semibold text-link">Open record<ArrowRight className="h-4 w-4" aria-hidden="true" /></span></span>
        </button>)}
        {!filtered.length ? <EmptyState className="border-t-0" icon={patients.length ? Search : Users} title={patients.length ? "No matching clients" : "No clients yet"} description={patients.length ? "Try another name or clear the filters." : "Add the first client to begin their story, record care and collect evidence in one place. Use synthetic details in this preview."} action={patients.length ? <Button variant="secondary" onClick={() => updateView({ query: "", filter: "all" })}>Clear filters</Button> : <Button onClick={(event) => { addPatientTrigger.current = event.currentTarget; setShowForm(true); }}><Plus className="size-4" aria-hidden="true" />Add first client</Button>} /> : null}
      </DividerList>
    </PageContainer>
  );
}

function AddPatientModal({ onClose, returnFocusRef }: { onClose(): void; returnFocusRef: RefObject<HTMLButtonElement | null> }) {
  const { addPatient } = useDemo();
  const formId = useId();
  const [name, setName] = useState("");
  const [age, setAge] = useState("");
  const [busy, setBusy] = useState(false);
  const saving = useRef(false);
  const [error, setError] = useState("");
  const [saved, setSaved] = useState(false);
  const savedNotice = useRef<HTMLParagraphElement>(null);
  useEffect(() => { if (saved) savedNotice.current?.focus(); }, [saved]);

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (saving.current || saved) return;
    const parsedAge = Number(age);
    if (!name.trim()) { setError("Enter a first name."); return; }
    if (!Number.isInteger(parsedAge) || parsedAge < 1 || parsedAge > 17) { setError("Enter a whole-number age from 1 to 17."); return; }
    saving.current = true;
    setBusy(true);
    setError("");
    try {
      await addPatient({ givenName: name.trim(), age: parsedAge, mode: "clinician_connected" });
      setSaved(true);
    } catch (cause) {
      setError(`We could not confirm that the client was added. Your entries are still here. ${cause instanceof Error ? cause.message : "Check the client list before trying again."}`);
    } finally {
      saving.current = false;
      setBusy(false);
    }
  }

  return <Modal title="Add client" busy={busy} dirty={saved ? false : undefined} resetKey={saved ? 1 : 0} onClose={onClose} returnFocusRef={returnFocusRef}
    footer={(requestClose) => <FormActions className="mt-5">{saved ? <Button onClick={requestClose}>Done</Button> : <><Button type="submit" form={formId} disabled={busy}>{busy ? "Adding client..." : "Add client"}</Button><Button variant="secondary" disabled={busy} onClick={requestClose}>Cancel</Button></>}</FormActions>}
  >
    {saved ? <p ref={savedNotice} role="status" tabIndex={-1} className="text-heading">{name.trim()} has been added to your client list.</p> : <form id={formId} onSubmit={submit} className="space-y-5">
      <FormIntro />
      <fieldset disabled={busy} className="space-y-5">
        <FormField label="First name" required><Input name="givenName" value={name} onChange={(event) => setName(event.target.value)} maxLength={40} required /></FormField>
        <FormField label="Age" required><Input name="age" type="number" min={1} max={17} step={1} value={age} onChange={(event) => setAge(event.target.value)} required /></FormField>
      </fieldset>
      <p className="text-xs leading-5 text-text-secondary">This creates a labelled synthetic record and a lead-clinician relationship. It does not create a clinical record.</p>
      {error ? <p role="alert" className="rounded-xl bg-error-light p-3 text-sm text-error">{error}</p> : null}
    </form>}
  </Modal>;
}
