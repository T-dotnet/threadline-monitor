import { useRef, useState } from "react";
import { displayDate } from "../domain/longitudinal";
import { formatMeasurementValue, instrumentName, roleName, scoreMethodName, sourceVersionLabel, recordedReporterName } from "../domain/presentation";
import { Button } from "../ui/button";
import { LabelValue, LabelValueList } from "../ui/label-value";
import { Modal } from "../ui/modal";
import { useDemo } from "./use-demo";

/** Opens the exact stored result, without widening access to original questionnaire responses. */
export function RecordedResultSource({ patientId, resultId, label = "View source" }: { patientId: string; resultId: string; label?: string }) {
  const { state } = useDemo();
  const [open, setOpen] = useState(false);
  const trigger = useRef<HTMLButtonElement>(null);
  const result = state.measurementResults.find((item) => item.patientId === patientId && item.id === resultId);
  if (!result) return <span>Source unavailable</span>;
  const definition = state.instrumentDefinitions.find((item) => item.key === result.instrumentKey && item.version === result.instrumentVersion);
  const person = recordedReporterName(state, result);
  const measure = definition?.displayName ?? instrumentName(result.instrumentKey);
  const child = state.patients.find((item) => item.id === patientId);
  return <><Button ref={trigger} variant="ghost" aria-haspopup="dialog" aria-label={`${label}: ${measure}, ${person}, ${displayDate(result.observedOn)}`} onClick={() => setOpen(true)}>{label}</Button>
    {open ? <Modal title="Recorded result source" context={child?.givenName} description={`${measure} · ${person} · ${displayDate(result.observedOn)}`} returnFocusRef={trigger} onClose={() => setOpen(false)} footer={(requestClose) => <Button variant="ghost" onClick={requestClose}>Close</Button>}>
      <LabelValueList><LabelValue label="Person reporting">{person}</LabelValue><LabelValue label="Observation date">{displayDate(result.observedOn)}</LabelValue><LabelValue label="Source">{result.sourceKind === "historical_import" ? "Historical import" : "Collected in Threadline"}</LabelValue><LabelValue label="Instrument edition">{sourceVersionLabel(result.instrumentVersion)}</LabelValue><LabelValue label="Scoring method">{scoreMethodName(result.scoringKey)} · {sourceVersionLabel(result.scoringVersion)}</LabelValue></LabelValueList>
      <h3 className="mt-6 text-base font-semibold text-heading">Original recorded values</h3>
      <LabelValueList className="mt-3">{Object.entries(result.values).map(([key, value]) => <LabelValue key={key} label={definition?.definition.domains.find((item) => item.key === key)?.label ?? key.replaceAll("_", " ")}>{Number.isFinite(value) ? formatMeasurementValue(value) : "Not recorded"}</LabelValue>)}</LabelValueList>
      {definition?.definition.sourceCitation ? <p className="mt-5 text-sm leading-6 text-text-secondary">{definition.definition.sourceCitation}</p> : null}
      <p className="mt-4 text-sm leading-6 text-text-secondary">This is the stored result for this person and date. Different people and instrument editions stay separate. Recorded changes do not establish a treatment effect.</p>
    </Modal> : null}</>;
}
