import { act, fireEvent, render, screen, within } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { initialDemoState } from "../src/data/fixtures";
import { measurementSeries, type MeasurementSeries } from "../src/domain/longitudinal";
import type { DemoState, MeasurementResult, MedicationEvent } from "../src/domain/model";

let currentState: DemoState;
vi.mock("../src/app/use-demo", () => ({ useDemo: () => ({ state: currentState }) }));
import { CombinedMeasurementResultChart, ConsolidatedMeasurementTrajectories } from "../src/app/ConsolidatedMeasurements";

const patientId = "synthetic-axis-patient";
const observers = new Set<TestResizeObserver>();
class TestResizeObserver {
  readonly targets = new Set<Element>();
  constructor(readonly callback: ResizeObserverCallback) { observers.add(this); }
  observe(target: Element) { this.targets.add(target); }
  unobserve(target: Element) { this.targets.delete(target); }
  disconnect() { this.targets.clear(); observers.delete(this); }
}
function resize(target: Element) {
  act(() => {
    for (const observer of [...observers]) {
      if (observer.targets.has(target)) observer.callback([], observer as unknown as ResizeObserver);
    }
  });
}
function viewport(element: HTMLElement, clientWidth = 320, scrollWidth = 544) {
  const dimensions = { clientWidth, scrollWidth };
  Object.defineProperties(element, {
    clientWidth: { configurable: true, get: () => dimensions.clientWidth },
    scrollWidth: { configurable: true, get: () => dimensions.scrollWidth },
  });
  return dimensions;
}
function result(id: string, observedOn: string, value: number, overrides: Partial<MeasurementResult> = {}): MeasurementResult {
  return {
    id, sessionId: `session-${id}`, patientId, observedOn,
    instrumentKey: "synthetic-axis-measure", instrumentVersion: "fixture-v1",
    scoringKey: "synthetic-summary", scoringVersion: "fixture-v1",
    informant: "teacher", raterKey: "teacher-a", raterLabel: "Teacher A",
    values: { domain_a: value }, answeredCounts: {}, calculationProvenance: {}, sourceKind: "collected", ...overrides,
  };
}
function medication(occurredOn = "2026-01-05"): MedicationEvent {
  return {
    id: "synthetic-event", patientId, occurredOn, eventType: "started", medicationName: "Synthetic treatment record",
    formulation: "Recorded formulation", doseValue: null, doseUnit: "mg", schedule: "As recorded",
    adherence: null, reason: "Synthetic QA record", sourceKind: "synthetic_fixture", sourceRecordKey: "synthetic-source",
  };
}
type Presentation = "inline" | "legacy";
function Chart({ presentation, series, contextSeries, patient = patientId }: { presentation: Presentation; series: MeasurementSeries[]; contextSeries?: MeasurementSeries[]; patient?: string }) {
  return presentation === "inline"
    ? <CombinedMeasurementResultChart patientId={patient} series={series} contextSeries={contextSeries} />
    : <ConsolidatedMeasurementTrajectories patientId={patient} series={series} defaultExpanded />;
}
function axes(root: HTMLElement = document.body) {
  return {
    lane: within(root).getByRole("region", { name: "Scrollable treatment timeline" }),
    plot: within(root).getByRole("region", { name: "Scrollable chart for Domain a" }),
  };
}

describe("Shared measurement and treatment date-axis alignment", () => {
  beforeEach(() => {
    currentState = { ...initialDemoState, measurementResults: [], medicationEvents: [], interventionEvents: [] };
    observers.clear();
    vi.stubGlobal("ResizeObserver", TestResizeObserver);
  });
  afterEach(() => vi.unstubAllGlobals());

  it.each<Presentation>(["inline", "legacy"])("starts both %s axes together when a person filter removes and restores the treatment lane", (presentation) => {
    currentState.measurementResults = [
      result("a1", "2026-01-11", 1), result("a2", "2026-01-21", 2),
      result("b1", "2026-01-01", 0, { raterKey: "teacher-b", raterLabel: "Teacher B" }),
      result("b2", "2026-01-21", 1, { raterKey: "teacher-b", raterLabel: "Teacher B" }),
    ];
    currentState.medicationEvents = [medication()];
    const all = measurementSeries(currentState.measurementResults);
    const selected = all.filter((series) => series.points[0].result.raterKey === "teacher-a");
    const { rerender } = render(<Chart presentation={presentation} series={all} contextSeries={all} />);
    const original = axes();
    fireEvent.scroll(original.plot, { target: { scrollLeft: 144 } });
    expect(original.lane.scrollLeft).toBe(144);

    rerender(<Chart presentation={presentation} series={selected} contextSeries={selected} />);
    expect(screen.queryByRole("region", { name: "Scrollable treatment timeline" })).not.toBeInTheDocument();
    expect(axesWithoutLane().scrollLeft).toBe(0);
    rerender(<Chart presentation={presentation} series={all} contextSeries={all} />);
    const restored = axes();
    expect(restored.plot).toBe(original.plot);
    expect(restored.lane).not.toBe(original.lane);
    expect(restored.plot.scrollLeft).toBe(0);
    expect(restored.lane.scrollLeft).toBe(restored.plot.scrollLeft);
    expect(restored.lane.querySelectorAll("svg text")[1]?.textContent).toBe(restored.plot.querySelector("svg [text-anchor='start']")?.textContent);
  });

  it.each<Presentation>(["inline", "legacy"])("restores the %s lane to the retained plot position when the date axis is unchanged", (presentation) => {
    currentState.measurementResults = [result("first", "2026-01-01", 0), result("last", "2026-01-21", 2)];
    currentState.medicationEvents = [medication()];
    const series = measurementSeries(currentState.measurementResults);
    const { rerender } = render(<Chart presentation={presentation} series={series} />);
    const original = axes();
    fireEvent.scroll(original.plot, { target: { scrollLeft: 144 } });
    currentState.medicationEvents = [];
    rerender(<Chart presentation={presentation} series={series} />);
    expect(screen.queryByRole("region", { name: "Scrollable treatment timeline" })).not.toBeInTheDocument();
    expect(axesWithoutLane()).toBe(original.plot);
    expect(original.plot.scrollLeft).toBe(144);
    currentState.medicationEvents = [medication()];
    rerender(<Chart presentation={presentation} series={series} />);
    const restored = axes();
    expect(restored.lane).not.toBe(original.lane);
    expect(restored.lane.scrollLeft).toBe(144);
    expect(restored.plot.scrollLeft).toBe(144);
  });

  it("preserves the offset when search or person filters retain the shared date extent", () => {
    currentState.measurementResults = [
      result("first", "2026-01-01", 0), result("last", "2026-01-21", 2),
      result("other", "2026-01-11", 1, { raterKey: "teacher-b", raterLabel: "Teacher B" }),
    ];
    currentState.medicationEvents = [medication()];
    const all = measurementSeries(currentState.measurementResults);
    const selected = all.filter((series) => series.points[0].result.raterKey === "teacher-b");
    const { rerender } = render(<Chart presentation="inline" series={all} contextSeries={all} />);
    fireEvent.scroll(axes().lane, { target: { scrollLeft: 144 } });
    rerender(<Chart presentation="inline" series={selected} contextSeries={all} />);
    expect(axes().lane.scrollLeft).toBe(144);
    expect(axes().plot.scrollLeft).toBe(144);
    expect(axes().plot.querySelectorAll("[data-rater-series]")).toHaveLength(1);
  });

  it("clamps both axes to the available viewport after resizing and supports scrolling from either axis", () => {
    currentState.measurementResults = [result("first", "2026-01-01", 0), result("last", "2026-01-21", 2)];
    currentState.medicationEvents = [medication()];
    render(<Chart presentation="inline" series={measurementSeries(currentState.measurementResults)} />);
    const { lane, plot } = axes();
    const laneSize = viewport(lane);
    const plotSize = viewport(plot);
    fireEvent.scroll(plot, { target: { scrollLeft: 200 } });
    expect(lane.scrollLeft).toBe(200);
    laneSize.clientWidth = 434;
    plotSize.clientWidth = 434;
    resize(plot);
    expect(plot.scrollLeft).toBe(110);
    expect(lane.scrollLeft).toBe(110);
    fireEvent.scroll(lane, { target: { scrollLeft: 25 } });
    expect(plot.scrollLeft).toBe(25);
    laneSize.clientWidth = 720;
    plotSize.clientWidth = 720;
    resize(lane);
    expect(lane.scrollLeft).toBe(0);
    expect(plot.scrollLeft).toBe(0);
    laneSize.clientWidth = 320;
    plotSize.clientWidth = 320;
    resize(lane);
    fireEvent.scroll(plot, { target: { scrollLeft: 180 } });
    expect(lane.scrollLeft).toBe(180);
  });

  it("reconciles legacy charts when a closed disclosure becomes measurable again", () => {
    currentState.measurementResults = [result("first", "2026-01-01", 0), result("last", "2026-01-21", 2)];
    currentState.medicationEvents = [medication()];
    render(<Chart presentation="legacy" series={measurementSeries(currentState.measurementResults)} />);
    const { lane, plot } = axes();
    const laneSize = viewport(lane);
    const plotSize = viewport(plot);
    fireEvent.scroll(lane, { target: { scrollLeft: 144 } });
    const disclosure = screen.getByText("Show trajectories with treatment context").closest("details")!;
    disclosure.open = false;
    laneSize.clientWidth = 0;
    plotSize.clientWidth = 0;
    resize(plot);
    expect(plot.scrollLeft).toBe(144);
    disclosure.open = true;
    laneSize.clientWidth = 500;
    plotSize.clientWidth = 500;
    resize(lane);
    expect(lane.scrollLeft).toBe(44);
    expect(plot.scrollLeft).toBe(44);
  });

  it("synchronizes every legacy plot without moving data tables or independent result groups", () => {
    currentState.measurementResults = [
      result("first", "2026-01-01", 0, { values: { domain_a: 0, domain_b: 1 } }),
      result("last", "2026-01-21", 2, { values: { domain_a: 2, domain_b: 3 } }),
    ];
    currentState.medicationEvents = [medication()];
    const series = measurementSeries(currentState.measurementResults);
    const { container } = render(<><Chart presentation="legacy" series={series} /><Chart presentation="inline" series={series.filter((item) => item.key.split("|")[4] === "domain_a")} /></>);
    const inline = container.querySelector<HTMLElement>('[data-ui="combined-measurement-result-chart"]')!;
    const legacy = screen.getByRole("heading", { name: "Measurements over time" }).closest<HTMLElement>('[data-ui="section"]')!;
    const plots = [...legacy.querySelectorAll<HTMLElement>('[data-measurement-time-scroll="plot"]')];
    const lane = within(legacy).getByRole("region", { name: "Scrollable treatment timeline" });
    const table = legacy.querySelector("table")!.parentElement!;
    table.scrollLeft = 12;
    const hash = window.location.hash;
    fireEvent.scroll(plots[1], { target: { scrollLeft: 144 } });
    expect(lane.scrollLeft).toBe(144);
    expect(plots.map((plot) => plot.scrollLeft)).toEqual([144, 144]);
    expect(axes(inline).lane.scrollLeft).toBe(0);
    expect(axes(inline).plot.scrollLeft).toBe(0);
    expect(table.scrollLeft).toBe(12);
    fireEvent.scroll(table, { target: { scrollLeft: 30 } });
    expect(lane.scrollLeft).toBe(144);
    expect(plots.map((plot) => plot.scrollLeft)).toEqual([144, 144]);
    expect(window.location.hash).toBe(hash);
  });

  it("starts a different patient or restored empty search at the beginning of its date axis", () => {
    currentState.measurementResults = [result("first", "2026-01-01", 0), result("last", "2026-01-21", 2)];
    currentState.medicationEvents = [medication()];
    const series = measurementSeries(currentState.measurementResults);
    const { rerender } = render(<Chart presentation="inline" series={series} />);
    fireEvent.scroll(axes().plot, { target: { scrollLeft: 144 } });
    rerender(<Chart presentation="inline" series={[]} />);
    expect(screen.getByText("No numeric measurements match these filters.")).toBeInTheDocument();
    rerender(<Chart presentation="inline" series={series} />);
    expect(axes().lane.scrollLeft).toBe(0);
    expect(axes().plot.scrollLeft).toBe(0);
    fireEvent.scroll(axes().lane, { target: { scrollLeft: 144 } });
    currentState.medicationEvents = [{ ...medication(), patientId: "other-synthetic-patient" }];
    rerender(<Chart presentation="inline" patient="other-synthetic-patient" series={series} />);
    expect(axes().lane.scrollLeft).toBe(0);
    expect(axes().plot.scrollLeft).toBe(0);
  });
});

function axesWithoutLane() { return screen.getByRole("region", { name: "Scrollable chart for Domain a" }); }
