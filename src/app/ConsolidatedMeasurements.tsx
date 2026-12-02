import { Activity } from "lucide-react";
import { displayDate, measurementDomainLabel, measurementSeries, trajectoryScale, type MeasurementSeries } from "../domain/longitudinal";
import { Badge } from "../ui/badge";
import { EmptyState, Section, SectionContent, SectionHeader } from "../ui/section";
import { EvidenceInfo } from "../ui/evidence-info";
import { useDemo } from "./use-demo";
import { medicationUnit, sentenceLabel } from "../domain/story";
import { instrumentName, roleName, scoreMethodName } from "../domain/presentation";

const styles = [
  { stroke: "var(--color-primary)", dash: "", marker: "circle" },
  { stroke: "var(--color-info)", dash: "7 4", marker: "square" },
  { stroke: "var(--color-warning)", dash: "2 4", marker: "diamond" },
] as const;

export function ConsolidatedMeasurementTrajectories({ patientId }: { patientId: string }) {
  const { state } = useDemo();
  const allSeries = measurementSeries(state.measurementResults.filter((item) => item.patientId === patientId));
  const groups = new Map<string, MeasurementSeries[]>();
  for (const series of allSeries) {
    const key = series.key.split("|").slice(0, 5).join("|");
    groups.set(key, [...(groups.get(key) ?? []), series]);
  }
  const trajectories = [...groups.entries()].filter(([, series]) => series.some((item) => item.points.length >= 2));
  const medicationEvents = state.medicationEvents.filter((item) => item.patientId === patientId).sort((left, right) => left.occurredOn.localeCompare(right.occurredOn));

  return <Section><SectionHeader><div className="flex items-start justify-between gap-3"><div><h2 className="font-serif text-2xl text-heading">Measurements over time</h2><p className="mt-1 text-sm text-text-secondary">Compatible results share a time axis while each person reporting remains a distinct series.</p></div><Activity className="h-5 w-5 text-primary" aria-hidden="true" /></div><EvidenceInfo explanationKey="uc-11-medication-history-and-outcome-charts" /></SectionHeader><SectionContent>
    {!trajectories.length ? <EmptyState compact className="border-t-0" icon={Activity} title="No trajectory to show yet" description="Two or more compatible submitted measurements will form a trajectory. Missing responses are not plotted or treated as zero." /> : <details><summary className="cursor-pointer font-semibold text-primary">Show trajectories with treatment context</summary><div className="mt-5 space-y-6">{trajectories.map(([key, series]) => <CompatibleGroup key={key} series={series} />)}{medicationEvents.length ? <section className="rounded-xl bg-workspace-bg p-4" aria-labelledby="treatment-context-heading"><h3 id="treatment-context-heading" className="font-semibold text-heading">Recorded treatment context</h3><div className="mt-3 flex flex-wrap gap-3">{medicationEvents.map((item) => <Section key={item.id} className="py-3 text-sm"><p className="font-semibold">{displayDate(item.occurredOn)}</p><p className="mt-1 text-text-secondary">{item.medicationName}: {sentenceLabel(item.eventType)}{item.doseValue === null ? "" : `, ${item.doseValue} ${medicationUnit(item.doseUnit)}`}</p></Section>)}</div><p className="mt-3 text-xs text-text-secondary">Treatment events provide temporal context only. Threadline does not attribute a recorded change to treatment.</p></section> : null}</div></details>}
    <p className="mt-4 text-xs text-text-secondary">Incompatible instruments, versions, scoring methods and individual raters are never silently combined. Recorded changes are descriptive, not proven treatment effects.</p>
  </SectionContent></Section>;
}

function CompatibleGroup({ series }: { series: MeasurementSeries[] }) {
  const parts = series[0].key.split("|");
  const domain = measurementDomainLabel(series[0].points[0]?.result.instrumentKey ?? "", parts[4] ?? "result");
  const instrument = instrumentName(series[0].points[0]?.result.instrumentKey ?? "Measure");
  const merged: MeasurementSeries = { ...series[0], points: series.flatMap((item) => item.points).sort((left, right) => left.date.localeCompare(right.date)) };
  const scale = trajectoryScale(merged);
  const timestamps = merged.points.map((point) => Date.parse(`${point.date}T00:00:00Z`));
  const first = Math.min(...timestamps);
  const last = Math.max(...timestamps);
  const x = (date: string) => 52 + ((Date.parse(`${date}T00:00:00Z`) - first) / Math.max(1, last - first)) * 504;
  const y = (value: number) => 14 + ((scale.maximum - value) / Math.max(0.0001, scale.maximum - scale.minimum)) * 104;

  return <section className="divider-row py-4"><div className="flex flex-wrap items-center justify-between gap-2"><h3 className="font-semibold text-heading">{instrument}: {domain}</h3><div className="flex flex-wrap gap-2">{series.map((item) => <Badge key={item.key} tone="info">{item.points.at(-1)?.result.raterLabel ?? roleName(item.informant)}</Badge>)}</div></div>
    <div className="mt-4 overflow-x-auto" role="img" aria-label={`${instrument} ${domain} trajectories from ${displayDate(merged.points[0].date)} to ${displayDate(merged.points.at(-1)!.date)}. Each informant and rater remains separate.`}><svg viewBox="0 0 600 160" className="min-w-[34rem]" aria-hidden="true">{[0, 25, 50, 75, 100].map((position) => { const value = scale.maximum - ((scale.maximum - scale.minimum) * position / 100); return <g key={position}><line x1="52" x2="556" y1={14 + position * 1.04} y2={14 + position * 1.04} stroke="var(--color-divider)" /><text x="44" y={18 + position * 1.04} textAnchor="end" className="fill-text-secondary text-[9px]">{value.toFixed(1)}</text></g>; })}{series.map((item, index) => { const style = styles[index % styles.length]; const points = item.points.map((point) => `${x(point.date)},${y(point.value)}`).join(" "); return <g key={item.key}>{item.points.length > 1 ? <polyline points={points} fill="none" stroke={style.stroke} strokeWidth="2" strokeDasharray={style.dash} /> : null}{item.points.map((point) => <Marker key={point.id} x={x(point.date)} y={y(point.value)} style={style} />)}</g>; })}<text x="52" y="151" className="fill-text-secondary text-[9px]">{displayDate(merged.points[0].date)}</text><text x="556" y="151" textAnchor="end" className="fill-text-secondary text-[9px]">{displayDate(merged.points.at(-1)!.date)}</text></svg></div>
    <div className="mt-3 flex flex-wrap gap-4 text-xs text-text-secondary">{series.map((item, index) => <span key={item.key} className="flex items-center gap-2"><span className="inline-block h-2.5 w-2.5 border-2" style={{ borderColor: styles[index % styles.length].stroke, borderRadius: styles[index % styles.length].marker === "circle" ? "999px" : "0", transform: styles[index % styles.length].marker === "diamond" ? "rotate(45deg)" : undefined }} />{item.points.at(-1)?.result.raterLabel ?? roleName(item.informant)}: {item.points.at(-1)?.value.toFixed(2)}</span>)}</div>
    <details className="mt-4"><summary className="cursor-pointer text-sm font-semibold text-primary">View accessible data table and provenance</summary><div className="mt-3 overflow-x-auto"><table className="w-full min-w-[36rem] text-left text-sm"><thead><tr className="border-b border-divider"><th className="pb-2 pr-3">Date</th><th className="pb-2 pr-3">Person reporting</th><th className="pb-2 pr-3">Value</th><th className="pb-2">Compatible identity</th></tr></thead><tbody>{series.flatMap((item) => item.points).sort((left, right) => right.date.localeCompare(left.date)).map((point) => <tr key={`${point.result.raterKey}-${point.id}`} className="border-b border-divider last:border-0"><td className="py-2 pr-3">{displayDate(point.date)}</td><td className="py-2 pr-3">{point.result.raterLabel ?? roleName(point.result.informant)}</td><td className="py-2 pr-3 font-semibold">{point.value.toFixed(2)}</td><td className="py-2 text-xs text-text-secondary">{instrumentName(point.result.instrumentKey)} version {point.result.instrumentVersion}, {scoreMethodName(point.result.scoringKey)} version {point.result.scoringVersion}</td></tr>)}</tbody></table></div></details>
  </section>;
}

function Marker({ x, y, style }: { x: number; y: number; style: (typeof styles)[number] }) {
  if (style.marker === "square") return <rect x={x - 4} y={y - 4} width="8" height="8" fill={style.stroke} />;
  if (style.marker === "diamond") return <rect x={x - 4} y={y - 4} width="8" height="8" fill={style.stroke} transform={`rotate(45 ${x} ${y})`} />;
  return <circle cx={x} cy={y} r="4" fill={style.stroke} />;
}
