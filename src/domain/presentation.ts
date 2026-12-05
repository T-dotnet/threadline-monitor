import type { DemoState, MeasurementResult } from "./model";
const instrumentNames: Record<string, string> = {
  swan: "SWAN",
  "snap-5": "SNAP-5",
  "rcads-25-youth": "RCADS-25 Youth",
  "rcads-25-caregiver": "RCADS-25 Caregiver",
  "wfirs-p": "WFIRS-P",
  "cgi-s": "CGI-S",
  "cgi-i": "CGI-I",
};

const scoreNames: Record<string, string> = {
  swan_domain_mean: "domain mean",
  rcads25_raw_tscore: "raw score and T-score",
  clinician_entered_rating: "clinician rating",
};

export function instrumentName(value: string): string {
  return instrumentNames[value.toLowerCase()] ?? titleCase(value);
}

export function scoreMethodName(value: string): string {
  return scoreNames[value.toLowerCase()] ?? titleCase(value);
}

export function roleName(value: string): string {
  const roles: Record<string, string> = { parent: "Caregiver", child: "Youth", teacher: "Teacher", clinician: "Clinician", family: "Family" };
  return roles[value.toLowerCase()] ?? titleCase(value);
}

export function titleCase(value: string): string {
  return value.replaceAll("_", " ").replaceAll("-", " ").replace(/\b\w/g, (letter) => letter.toUpperCase());
}

/** Display scores consistently without inventing precision or changing stored values. */
export function formatMeasurementValue(value: number): string {
  return new Intl.NumberFormat("en-AU", { maximumFractionDigits: 2 }).format(value);
}

/** Readable labels for recorded editions; stored keys and matching remain unchanged. */
export function sourceVersionLabel(value: string): string {
  const phenx = value.match(/^phenx-px(\d+)(?:-domain-mean-v(\d+))?$/);
  if (phenx) return phenx[2] ? `Domain mean, version ${phenx[2]}` : `PhenX Toolkit protocol ${phenx[1]}`;
  return value.replaceAll("_", " ").replaceAll("-", " ").replace(/\bv(\d+)\b/g, "version $1");
}

/** Human distinction for separate recorded identities that share a display label. */
export function reporterQualifier(state: DemoState, result: MeasurementResult): string {
  const name = result.raterLabel ?? roleName(result.informant);
  const identity = (item: MeasurementResult) => `${item.informant}:${item.raterKey ?? "unidentified"}`;
  const identities = [...new Set(state.measurementResults.filter((item) => item.patientId === result.patientId && (item.raterLabel ?? roleName(item.informant)) === name).map(identity))].sort();
  return identities.length > 1 ? `Reporter ${identities.indexOf(identity(result)) + 1}` : "";
}
export function recordedReporterName(state: DemoState, result: MeasurementResult): string {
  return [result.raterLabel ?? roleName(result.informant), reporterQualifier(state, result)].filter(Boolean).join(" · ");
}
