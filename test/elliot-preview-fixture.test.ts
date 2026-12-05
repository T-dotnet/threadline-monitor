import { describe, expect, it } from 'vitest';
import { initialDemoState } from '../src/data/fixtures';
import { definitionHash, scoreResponses } from '../src/domain/instrument';
import { validateReportForApproval } from '../src/domain/report-content-selection';
import { seedEvidenceExamples } from '../preview/ux/evidence-examples';
import { seedReviewExamples } from '../preview/ux/review-examples';
import { seedLongitudinalPatient, longitudinalPatientId as pid } from '../preview/ux/longitudinal-patient';
import { seedElliotResultsAndReviews } from '../preview/ux/elliot-results-reviews';
function fixture(){const s=structuredClone(initialDemoState);seedEvidenceExamples(s,'other');seedReviewExamples(s,'other','reviewer');seedLongitudinalPatient(s,'reviewer');return s;}
describe('Elliot longitudinal results and reviews',()=>{
 it('retains existing patients and calculates all twelve results from valid submitted responses',async()=>{
  const s=fixture(),before=s.measurementResults.filter(r=>r.patientId!=='ux-client-elliot');seedElliotResultsAndReviews(s,'reviewer');
  expect(s.measurementResults.filter(r=>r.patientId!==pid)).toEqual(before);
  const results=s.measurementResults.filter(r=>r.patientId===pid);expect(results).toHaveLength(12);
  const d=s.instrumentDefinitions.find(d=>d.key==='swan')!;expect(await definitionHash(d.definition)).toBe(d.contentHash);
  for(const r of results){const session=s.measurementSessions.find(x=>x.id===r.sessionId)!;expect(session.responses).toHaveLength(18);expect(session.status).toBe('submitted');const score=scoreResponses(d.definition,d.contentHash,session.responses);expect(r.values).toEqual(score.values);expect(r.answeredCounts).toEqual(score.answeredCounts);expect(s.measurementRequests.find(x=>x.id===session.requestId)?.completedAt).toBe(session.submittedAt);}
 });
 it('links six completed reviews, preserves dated report snapshots and keeps family content separate',()=>{
  const s=fixture();seedElliotResultsAndReviews(s,'reviewer');const reviews=s.reviewInstances.filter(r=>r.patientId===pid);expect(reviews).toHaveLength(6);
  for(const [i,r] of reviews.entries()) {expect(r.status).toBe('approved');expect(r.previousReviewId).toBe(i?reviews[i-1].id:null);const sections=s.reviewSections.filter(x=>x.reviewId===r.id);expect(sections).toHaveLength(8);expect(sections.every(x=>x.status==='reviewed')).toBe(true);const reports=s.reviewReports.filter(x=>x.reviewId===r.id);expect(reports).toHaveLength(2);for(const report of reports){expect(validateReportForApproval(report.documentType,report.content)).toEqual([]);expect(report.status).toBe('approved');expect(report.sharingStatus).toBe('withheld');const data=report.content.reportData as {measurements:{observedOn:string;informant:string}[]};expect(data.measurements.every(x=>x.observedOn<=r.scheduledOn!)).toBe(true);if(report.audience==='family')expect(data.measurements.every(x=>x.informant==='parent')).toBe(true);}}
 });
});
