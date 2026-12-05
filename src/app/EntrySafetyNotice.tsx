import { Disclosure } from "../ui/disclosure";

/** Reuses the existing family Help and safety guidance at the point of entry. */
export function EntrySafetyNotice() {
  return <div className="my-4 text-sm leading-6 text-text-secondary">
    <p>Not for urgent help. Entries are not continuously monitored.</p>
    <Disclosure><summary>Help and safety</summary><p className="mt-3">Threadline is not an emergency service. Contact your treating clinician or GP if you have concerns, or <a className="font-semibold underline" href="tel:000">call 000 in an emergency</a>.</p></Disclosure>
  </div>;
}
