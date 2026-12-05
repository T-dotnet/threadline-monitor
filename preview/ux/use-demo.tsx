import { createContext, useContext, useMemo, useState, type ReactNode } from 'react';
import { initialDemoState } from '../../src/data/fixtures';
import { localCalendarDate } from '../../src/domain/calendar-date';
import { definitionHash, validateResponse, scoreResponses } from '../../src/domain/instrument';
import { parseVerifiedEvidencePackage } from '../../src/domain/evidence-package';
import { parseVerifiedMeasurementImport } from '../../src/domain/measurement-import';
import { seedEvidenceExamples } from './evidence-examples';
import { exampleReport, exampleReviewConfiguration, seedReviewExamples } from './review-examples';
import { examplePdfArtifacts } from './review-preview';
import { seedLongitudinalPatient } from './longitudinal-patient';
import { seedElliotResultsAndReviews } from './elliot-results-reviews';


const id = 'ux-client-anika';
const context = createContext<any>(null);
const clinician = {id:'ux-clinician',displayName:'Local UX reviewer',givenName:'Dan',role:'clinician',status:'approved',subtitle:'Synthetic clinician'};
const family = {id:'ux-family',displayName:'Local family reviewer',givenName:'Dan',role:'family',status:'active',subtitle:'Synthetic family'};
function fixture() {
 const state:any = structuredClone(initialDemoState);
 state.users=[clinician,family]; state.currentUserId=clinician.id;
 state.patients=[{...state.patients[0],id,givenName:'Anika',age:10,createdAt:'2026-07-01T00:00:00Z',nextReviewDate:'2026-12-07'}, {...state.patients[0],id:'ux-client-noah',givenName:'Noah',age:9,nextReviewDate:'2026-12-14'}];
 state.relationships=[{id:'ux-relationship',patientId:id,userId:clinician.id,displayName:'Your clinician',role:'lead_clinician',status:'active',createdAt:'2026-07-01T00:00:00Z'}];
 state.actions=[{id:'ux-task-1',patientId:id,audience:'family',status:'open',title:'Weekly check-in (UI fixture)',detail:'A synthetic task for testing findability. Completion is not connected in this sandbox.'},{id:'ux-task-2',patientId:id,audience:'family',status:'open',title:'Review your everyday goal (UI fixture)',detail:'A second synthetic task for testing the complete task list.'}]; state.measurementRequests=[]; state.timeline=[]; state.clinicalReviews=[];
 state.careCommunicationThreads=[{id:'ux-message',patientId:id,subject:'A synthetic message for your family',communicationType:'care_coordination',status:'open'}];
 state.careCommunicationEntries=[{id:'ux-message-entry',threadId:'ux-message',authorId:clinician.id,authorRole:'clinician',body:'This is a local interface fixture. Opening this message lets you read its content before marking it as read.',createdAt:'2026-12-02T01:00:00Z'}];
 state.messageReadReceipts=[];
 state.measurementPlans=[{id:'ux-plan',patientId:id,name:'Monitoring plan',status:'active',currentVersion:3}];
 state.measurementPlanVersions=[{id:'ux-plan-version',planId:'ux-plan',version:3,profileKey:'ux-layout-fixture',stageKey:'saved-stage',effectiveFrom:'2026-11-30'}];
 state.measurementProfiles=[{id:'ux-profile',key:'ux-layout-fixture',version:1,name:'Local UI fixture',provisional:true,definition:{defaultStage:'default-stage',stages:[{key:'default-stage',label:'Profile default (local fixture)',purpose:'Local interface test only.',items:[],recordRequirements:[]},{key:'saved-stage',label:'Saved stage (local fixture)',purpose:'Local interface test only.',items:[],recordRequirements:[]}]}}];
 state.measurementPlanItems=[];
 state.strengthReflections=[{id:'ux-strength',patientId:id,category:'strength',reflection:'Musical',observedOn:'2026-11-30',informant:'parent',sourceKind:'family_entry',sourceRecordKey:'ux-strength'}];
 state.everydayObservations=[{id:'ux-note',patientId:id,category:'everyday',observationDate:'2026-12-02',observation:'A local synthetic note for testing the current chapter and record navigation.',informant:'parent',version:1,sourceKind:'family_entry',sourceRecordKey:'ux-note',submittedAt:'2026-12-02T00:00:00Z'}];
 state.personalisedGoals=[{id:'ux-goal',patientId:id,title:'Morning routine',description:'A synthetic everyday goal for interface testing.',ownerType:'family_defined',measurementType:'numeric',unit:'mornings',targetDate:null,status:'active',sourceKind:'family_entry',sourceRecordKey:'ux-goal'}];
 state.goalProgress=[{id:'ux-example-goal-update',goalId:'ux-goal',patientId:id,observedOn:'2026-12-01',value:{kind:'numeric',value:3},note:'Progress recorded as a count of mornings.',sourceKind:'local_fixture',sourceRecordKey:'ux-example-goal-update'}];
 state.personalisedGoals.push(...[
  {id:'ux-goal-paused',title:'Practise keyboard',description:'A synthetic family goal, paused while choosing a new practice time.',status:'paused'},
  {id:'ux-goal-achieved',title:'Pack school bag',description:'A synthetic family goal about preparing the school bag.',status:'achieved'},
  {id:'ux-goal-closed',title:'Read together',description:'A synthetic goal kept here with its earlier updates.',status:'closed'},
 ].map(goal=>({...state.personalisedGoals[0],...goal,measurementType:'qualitative',unit:'',sourceRecordKey:goal.id})));
 state.goalProgress.push({id:'ux-goal-bag-update',goalId:'ux-goal-achieved',patientId:id,observedOn:'2026-12-02',value:{kind:'qualitative',text:'The family recorded that the bag was packed together.'},note:'The family recorded that the bag was packed together.',sourceKind:'family_entry',sourceRecordKey:'ux-goal-bag-update'});
 state.goalStatusEvents=[];
 state.clinicalInformationRecords=[{id:'ux-example-school',patientId:id,recordType:'school_performance',status:'reported',title:'School routines update',detail:'Information shared about everyday school routines. No clinical interpretation is generated.',observedOn:'2026-12-02',setting:'School',structuredData:{provisionalConfiguration:true,interpretation:'none'},clinicianId:clinician.id,sourceKind:'local_fixture',sourceRecordKey:'ux-example-school',createdAt:'2026-12-02T01:00:00Z'},{id:'ux-example-home',patientId:id,recordType:'daily_functioning',status:'reported',title:'Family routines discussion',detail:'A record of the family routines discussion.',observedOn:'2026-11-30',setting:'Home',structuredData:{provisionalConfiguration:true,interpretation:'none'},clinicianId:clinician.id,sourceKind:'local_fixture',sourceRecordKey:'ux-example-home',createdAt:'2026-11-30T01:00:00Z'}];
 state.interventionEvents=[{id:'ux-example-support',patientId:id,interventionType:'school_adjustment',title:'Learning support discussion',detail:'A recorded support discussion. This is not a treatment recommendation.',occurredOn:'2026-11-29',endedOn:null,sourceKind:'local_fixture',sourceRecordKey:'ux-example-support'}];
 state.careActivityRecords=[{id:'ux-example-activity',patientId:id,activityType:'psychoeducation',title:'Family information session',status:'completed',occurredOn:'2026-12-01',endedOn:null,reportedBy:'clinician',detail:'A completed care activity, with its reporter and date retained.',sourceKind:'local_fixture',sourceRecordKey:'ux-example-activity'}];
 state.sleepObservations=[{id:'ux-example-sleep',patientId:id,observedOn:'2026-12-01',informant:'parent',responseState:'not_sure',sleepLatencyBand:null,bedtime:null,wakeTime:null,context:'The parent is unsure about this sleep observation. No times or clinical conclusions are supplied.',baselineStatus:'not_baseline',sourceKind:'local_fixture',sourceRecordKey:'ux-example-sleep',createdAt:'2026-12-01T01:00:00Z'}];
 state.clinicalReviews=[{id:'ux-example-review',patientId:id,reviewedOn:'2026-11-28',summary:'A care discussion took place. Clinical findings and treatment recommendations are not supplied.',sourceKind:'local_fixture',sourceRecordKey:'ux-example-review'}];
 state.reviewInstances=[]; state.reviewReports=[];
 seedEvidenceExamples(state, id);
 seedReviewExamples(state, id, clinician.id);
 seedLongitudinalPatient(state, clinician.id);
 seedElliotResultsAndReviews(state, clinician.id);
 return state;
}
export function DemoProvider({children}:{children:ReactNode}) {
 const [state,setState]=useState<any>(fixture);
 const [user,setUser]=useState<any>(()=>new URLSearchParams(window.location.search).get('view')==='family'?family:clinician);
 async function append(collection:string,input:any,extra:any={}) {
  await new Promise(r=>setTimeout(r,500));
  const rid=crypto.randomUUID();
  setState((s:any)=>({...s,[collection]:[...(s[collection]??[]),{...input,...extra,id:rid,createdAt:new Date().toISOString(),sourceKind:'local_fixture',sourceRecordKey:rid}]}));
  return rid;
 }
 const methods=useMemo(()=>({
  state,user,localPreview:true,loading:false,error:null,recoveringPassword:false,
  store:{accessiblePatients:(s:any)=>user?.role==='family'?s.patients.filter((p:any)=>p.id===id):s.patients,patientForUser:(s:any,pid:string)=>s.patients.find((p:any)=>p.id===pid)},
  createSupportRequest:async(input:any)=>{
   const key='threadline-clinician-5196-support-requests';
   const requests=JSON.parse(localStorage.getItem(key)??'[]');
   const request={...input,id:crypto.randomUUID(),createdAt:new Date().toISOString(),status:'local_only',createdBy:user.id};
   localStorage.setItem(key,JSON.stringify([...requests,request]));
   setState((s:any)=>({...s,platformOperations:{...s.platformOperations,supportRequests:[...s.platformOperations.supportRequests,request]}}));
   return request.id;
  },
  recordOperationalEvent:async()=>{},
  refresh:async()=>{},signOut:async()=>setUser(null),signIn:async()=>setUser(clinician),
  importMeasurement:async(patientId:string,input:unknown)=>{
   if(user?.role!=='clinician'||!state.patients.some((p:any)=>p.id===patientId))throw new Error('Clinician access to this record is required.');
   const parsed=await parseVerifiedMeasurementImport(input);
   if(parsed.schemaVersion!=='1.0'||parsed.subject.externalId!==patientId||parsed.subject.namespace!=='threadline.monitor.synthetic')throw new Error('The imported measurement does not match this synthetic record.');
   const snapshot=structuredClone(parsed);
   setState((s:any)=>{
    const duplicate=s.measurementImports.some((item:any)=>item.patientId===patientId&&item.originalImport?.sourceSystem===parsed.sourceSystem&&item.originalImport?.sourceRecordId===parsed.sourceRecordId&&item.originalImport?.sourceVersion===parsed.sourceVersion);
    if(duplicate)return s;
    const record={importId:crypto.randomUUID(),exchangeId:parsed.exchangeId,patientId,instrumentKey:parsed.instrument.key,instrumentVersion:parsed.instrument.version,respondent:parsed.informant.role,importedAt:new Date().toISOString(),importedBy:user.id,originalImport:snapshot,recordedAt:parsed.measuredAt,measuredAt:parsed.measuredAt,submittedAt:parsed.submittedAt,exportedAt:parsed.exportedAt,definitionHash:parsed.instrument.definitionHash,informantIdentity:parsed.informant,scoringProvenance:parsed.scoring,sharingAuthorisation:parsed.sharingAuthorisation,patientMatchSnapshot:parsed.subject};
    return {...s,measurementImports:[...s.measurementImports,record]};
   });
  },
  importEvidencePackage:async(patientId:string,input:unknown)=>{
   if(user?.role!=='clinician'||!state.patients.some((p:any)=>p.id===patientId))throw new Error('Clinician access to this record is required.');
   const parsed=await parseVerifiedEvidencePackage(input);
   if(parsed.schemaVersion!=='1.0'||parsed.subject.externalId!==patientId||parsed.subject.namespace!=='threadline.monitor.synthetic')throw new Error('The evidence package does not match this synthetic record.');
   const snapshot=structuredClone(parsed);
   setState((s:any)=>{
    const duplicate=s.evidenceImports.some((item:any)=>item.patientId===patientId&&item.sourceSystem===parsed.sourceSystem&&item.sourceRecordId===parsed.sourceRecordId&&item.sourceVersion===parsed.sourceVersion);
    if(duplicate)return s;
    const importId=crypto.randomUUID();
    const record={id:importId,packageId:parsed.packageId,patientId,sourceSystem:parsed.sourceSystem,sourceRecordId:parsed.sourceRecordId,sourceVersion:parsed.sourceVersion,importedAt:new Date().toISOString(),importedBy:user.id,originalPackage:snapshot,packageKind:parsed.packageKind,sharingAuthorisation:parsed.sharingAuthorisation,patientMatchSnapshot:parsed.subject,sealSnapshot:parsed.seal};
    const items=snapshot.items.map(item=>({id:crypto.randomUUID(),evidenceImportId:importId,patientId,sourceItemId:item.sourceItemId,sourceVersion:item.sourceVersion,category:item.category,sourceStatus:item.status,observedAt:item.observedAt??null,recordedAt:item.recordedAt,informant:item.informant,provenance:item.provenance,collectedState:item.collectedState,verification:item.verification,payload:item.payload,instrumentSnapshot:item.instrument??{},responseSnapshot:item.responses??[],documentSnapshot:item.sourceDocument??{},supersedesSourceItemId:item.supersedesSourceItemId??null,relevanceStatus:'not_reviewed',relevanceNote:'',reviewedAt:null}));
    return {...s,evidenceImports:[...s.evidenceImports,record],evidenceImportItems:[...s.evidenceImportItems,...items]};
   });
  },
  startClinicalReview:async(patientId:string,reviewType:string,scheduledOn:string,configurationKey:string)=>{
   if(user?.role!=='clinician') throw new Error('Clinician access is required.');
   const existing=state.reviewInstances.find((r:any)=>r.patientId===patientId&&!['approved','shared','superseded','cancelled'].includes(r.status));
   if(existing) return existing.id;
   const rid=crypto.randomUUID(),now=new Date().toISOString();
   setState((s:any)=>({...s,reviewInstances:[...s.reviewInstances,{id:rid,patientId,reviewerId:user.id,reviewType,status:'in_progress',configurationKey:configurationKey||exampleReviewConfiguration.key,configurationVersion:1,scheduledOn,startedAt:now,approvedAt:null,previousReviewId:null,preparationSnapshot:{syntheticExample:true},createdAt:now}]}));return rid;
  },
  saveReviewSection:async(reviewId:string,sectionKey:string,status:string,content:any,sourceReferences:any[],statusReason:string)=>{
   if(user?.role!=='clinician') throw new Error('Clinician access is required.');
   const review=state.reviewInstances.find((r:any)=>r.id===reviewId);
   if(!review||['approved','shared','superseded','cancelled'].includes(review.status)) throw new Error('This review is not editable.');
   setState((s:any)=>({...s,reviewSections:[...s.reviewSections.filter((r:any)=>r.reviewId!==reviewId||r.sectionKey!==sectionKey),{id:`${reviewId}-${sectionKey}`,reviewId,patientId:review.patientId,sectionKey,status,content,sourceReferences,statusReason,updatedAt:new Date().toISOString()}]}));
  },
  generateReviewOutputs:async(reviewId:string,nextReviewDate:string,carePlan:any,clinicalContent:any,familyContent:any)=>{
   if(user?.role!=='clinician') throw new Error('Clinician access is required.');
   const review=state.reviewInstances.find((r:any)=>r.id===reviewId);if(!review)throw new Error('Review unavailable.');
   const clinical=exampleReport(review,'clinician',clinicalContent),familyReport=exampleReport(review,'family',familyContent);
   setState((s:any)=>({...s,reviewInstances:s.reviewInstances.map((r:any)=>r.id===reviewId?{...r,status:'draft_completed'}:r),reviewReports:[...s.reviewReports.filter((r:any)=>r.reviewId!==reviewId||r.status!=='draft'),clinical,familyReport],carePlanVersions:[...s.carePlanVersions.filter((r:any)=>r.reviewId!==reviewId||r.status!=='draft'),{id:`${reviewId}-plan`,patientId:review.patientId,reviewId,version:1,status:'draft',content:carePlan,sourceSnapshot:{syntheticExample:true},approvedAt:null,supersedesId:null}]}));return {carePlanId:`${reviewId}-plan`,clinicianReportId:clinical.id,familyReportId:familyReport.id};
  },
  updateDraftReportContent:async(reportId:string,content:any)=>setState((s:any)=>({...s,reviewReports:s.reviewReports.map((r:any)=>r.id===reportId&&r.status==='draft'?{...r,content}:r)})),
  approveReviewBundleWithArtifacts:async(reviewId:string,approveFamily:boolean,nextReviewDate:string,clinicalPdf:string,familyPdf:string|null)=>{
   if(user?.role!=='clinician') throw new Error('Clinician access is required.');
   const now=new Date().toISOString();for(const report of state.reviewReports.filter((r:any)=>r.reviewId===reviewId&&(r.audience==='clinician'||approveFamily))){const pdf=report.audience==='clinician'?clinicalPdf:familyPdf;if(!pdf)throw new Error('The example PDF is missing.');examplePdfArtifacts.set(`${report.id}:${report.version}`,Uint8Array.from(atob(pdf),c=>c.charCodeAt(0)));}
   setState((s:any)=>({...s,reviewInstances:s.reviewInstances.map((r:any)=>r.id===reviewId?{...r,status:'approved',approvedAt:now}:r),reviewReports:s.reviewReports.map((r:any)=>r.reviewId===reviewId&&(r.audience==='clinician'||approveFamily)?{...r,status:'approved',approvedAt:now,approvedBy:user.id,sharingStatus:'withheld'}:r),carePlanVersions:s.carePlanVersions.map((r:any)=>r.reviewId===reviewId?{...r,status:'approved',approvedAt:now}:r)}));
  },
  markCareCommunicationRead:async(threadId:string)=>setState((s:any)=>({...s,messageReadReceipts:[...s.messageReadReceipts,{id:crypto.randomUUID(),threadId,userId:user.id,readThroughAt:new Date().toISOString()}]})),
  startMeasurementSession:async(patientId:string,requestId:string,informant:string,context:any={})=>{
   const request=state.measurementRequests.find((q:any)=>q.id===requestId&&q.patientId===patientId&&q.respondent===informant&&['issued','pending','in_progress','overdue'].includes(q.status));
   if(!request||(user?.role==='family'&&(patientId!==id||informant!=='parent')))throw new Error('This synthetic questionnaire is unavailable.');
   const existing=state.measurementSessions.find((s:any)=>s.requestId===requestId&&s.contributorId===user.id&&['draft','in_progress'].includes(s.status));
   if(existing)return existing.id;
   const record=state.instrumentDefinitions.find((d:any)=>d.id===request.instrumentDefinitionId);
   if(!record||!record.definition.eligibleInformants.includes(informant))throw new Error('The saved instrument definition is unavailable.');
   const sessionId=crypto.randomUUID(),now=new Date().toISOString(),hash=await definitionHash(record.definition);
   setState((s:any)=>({...s,measurementRequests:s.measurementRequests.map((q:any)=>q.id===requestId?{...q,status:'in_progress'}:q),measurementSessions:[...s.measurementSessions,{id:sessionId,patientId,requestId,instrumentKey:record.key,instrumentVersion:record.version,definitionHash:hash,informant,status:'in_progress',context:{purpose:'Local interface verification',source:'local_synthetic_fixture',...context},startedAt:now,savedAt:now,submittedAt:null,contributorId:user.id,contributorLabel:user.displayName,invitationId:null,assistance:{},responses:[]}]}));
   return sessionId;
  },
  saveMeasurementResponse:async(sessionId:string,itemKey:string,responseState:any,rawValue:any)=>{
   const session=state.measurementSessions.find((s:any)=>s.id===sessionId&&s.contributorId===user.id&&['draft','in_progress'].includes(s.status));
   if(!session)throw new Error('This synthetic draft is unavailable.');
   const definition=state.instrumentDefinitions.find((d:any)=>d.key===session.instrumentKey&&d.version===session.instrumentVersion)?.definition;
   if(!definition)throw new Error('The saved instrument definition is unavailable.');
   const response={itemKey,state:responseState,rawValue},error=validateResponse(definition,response);
   if(error)throw new Error(error);
   await new Promise(r=>setTimeout(r,300));const now=new Date().toISOString();
   setState((s:any)=>({...s,measurementSessions:s.measurementSessions.map((draft:any)=>draft.id===sessionId?{...draft,savedAt:now,responses:[...draft.responses.filter((r:any)=>r.itemKey!==itemKey),{...response,savedAt:now}]}:draft)}));
  },
  submitMeasurementSession:async(sessionId:string,observedOn:string)=>{
   const session=state.measurementSessions.find((s:any)=>s.id===sessionId&&s.contributorId===user.id&&['draft','in_progress'].includes(s.status));
   if(!session)throw new Error('This synthetic draft is unavailable.');
   const definition=state.instrumentDefinitions.find((d:any)=>d.key===session.instrumentKey&&d.version===session.instrumentVersion)?.definition;
   if(!definition)throw new Error('The saved instrument definition is unavailable.');
   const result=scoreResponses(definition,session.definitionHash,session.responses,session.context.rcads25Norm??{}),now=new Date().toISOString();
   setState((s:any)=>({...s,measurementSessions:s.measurementSessions.map((draft:any)=>draft.id===sessionId?{...draft,status:'submitted',submittedAt:now}:draft),measurementRequests:s.measurementRequests.map((q:any)=>q.id===session.requestId?{...q,status:'completed',completedAt:now}:q),measurementResults:[...s.measurementResults,{id:crypto.randomUUID(),sessionId,patientId:session.patientId,instrumentKey:session.instrumentKey,instrumentVersion:session.instrumentVersion,informant:session.informant,observedOn,scoringKey:result.scoringKey,scoringVersion:result.scoringVersion,values:result.values,answeredCounts:result.answeredCounts,calculationProvenance:{...result.provenance,syntheticOnly:true},sourceKind:'collected',raterKey:user.id,raterLabel:user.displayName}]}));
  },
  createCareCommunication:async(patientId:string,type:string,subject:string,body:string)=>{
   if(!state.patients.some((p:any)=>p.id===patientId)||(user?.role==='family'&&patientId!==id)||!subject.trim()||!body.trim())throw new Error('Choose an available synthetic record and enter a subject and message.');
   const threadId=await append('careCommunicationThreads',{patientId,subject:subject.trim(),communicationType:type,status:'open',createdBy:user.id,updatedAt:new Date().toISOString()});
   await append('careCommunicationEntries',{threadId,patientId,authorId:user.id,authorRole:user.role,body:body.trim()});
   return threadId;
  },
  replyCareCommunication:async(threadId:string,body:string)=>{
   const thread=state.careCommunicationThreads.find((t:any)=>t.id===threadId&&t.status==='open'&&(user?.role!=='family'||t.patientId===id));
   if(!thread||!body.trim())throw new Error('This synthetic conversation is unavailable, or the reply is empty.');
   return append('careCommunicationEntries',{threadId,patientId:thread.patientId,authorId:user.id,authorRole:user.role,body:body.trim()});
  },
  closeCareCommunication:async(threadId:string)=>{
   const thread=state.careCommunicationThreads.find((t:any)=>t.id===threadId&&(user?.role!=='family'||t.patientId===id));
   if(!thread)throw new Error('This synthetic conversation is unavailable.');
   setState((s:any)=>({...s,careCommunicationThreads:s.careCommunicationThreads.map((t:any)=>t.id===threadId?{...t,status:'closed',closedBy:user.id,closedAt:new Date().toISOString()}:t)}));
  },
  confirmMeasurementBaseline:async(patientId:string,source:any,baselineType:string,note:string)=>{
   if(user?.role!=='clinician'||!state.patients.some((p:any)=>p.id===patientId))throw new Error('Clinician access to this record is required.');
   const record=source.resultId?state.measurementResults.find((r:any)=>r.id===source.resultId&&r.patientId===patientId):state.measurementImports.find((r:any)=>r.importId===source.measurementImportId&&r.patientId===patientId);
   if(!record)throw new Error('The source measurement is unavailable.');
   await append('measurementBaselines',{patientId,resultId:source.resultId??null,measurementImportId:source.measurementImportId??null,baselineType,note,confirmedBy:user.id,confirmedAt:new Date().toISOString()});
  },
  reviewEvidenceImportItem:async(itemId:string,relevanceStatus:string,relevanceNote='')=>{
   if(user?.role!=='clinician'||!state.evidenceImportItems.some((item:any)=>item.id===itemId))throw new Error('Clinician access to this source item is required.');
   if(relevanceStatus!=='relevant'&&!relevanceNote.trim())throw new Error('Record the reason for this review decision.');
   setState((s:any)=>({...s,evidenceImportItems:s.evidenceImportItems.map((item:any)=>item.id===itemId?{...item,relevanceStatus,relevanceNote,reviewedAt:new Date().toISOString()}:item)}));
  },
  recordMedicationEvent:async(input:any)=>append('medicationEvents',input),
  recordClinicalInformation:async(input:any)=>append('clinicalInformationRecords',input,{clinicianId:clinician.id}),
  recordInterventionEvent:async(input:any)=>append('interventionEvents',input,{endedOn:null}),
  recordCareActivity:async(input:any)=>append('careActivityRecords',input,{endedOn:null}),
  recordClinicalReview:async(input:any)=>append('clinicalReviews',input),
  recordTolerability:async(input:any)=>append('tolerabilityObservations',input,{originalResponse:input}),
  recordPhysicalHealth:async(input:any)=>append('physicalHealthMeasurements',input,{bmi:null,ageMonths:null,heightZ:null,heightPercentile:null,weightZ:null,weightPercentile:null,bmiZ:null,bmiPercentile:null,calculationProvenance:{},growthReference:{},recordStatus:'active'}),
  configurePhysicalMonitoring:async(input:any)=>append('physicalMonitoringRequirements',input),
  // Local UI-only save paths. These never contact a database or send invitations.
  configureMeasurementPlanItem:async(planId:string,definitionId:string,informant:string,cadence:string)=>{
   const plan=state.measurementPlans.find((p:any)=>p.id===planId);
   const definition=state.instrumentDefinitions.find((d:any)=>d.id===definitionId&&d.isActive);
   if(!plan||plan.status==='completed'||!definition||!definition.definition.eligibleInformants.includes(informant))throw new Error('The selected plan or measure is unavailable.');
   await new Promise(r=>setTimeout(r,500));
   setState((s:any)=>{
    const current=s.measurementPlans.find((p:any)=>p.id===planId);
    const previous=s.measurementPlanVersions.find((v:any)=>v.planId===planId&&v.version===current.currentVersion);
    const versionId=crypto.randomUUID(),version=current.currentVersion+1;
    const existing=s.measurementPlanItems.filter((i:any)=>i.planVersionId===previous?.id);
    const copied=existing.filter((i:any)=>i.instrumentDefinitionId!==definitionId||i.informant!==informant).map((i:any)=>({...i,id:crypto.randomUUID(),planVersionId:versionId}));
    return {...s,measurementPlans:s.measurementPlans.map((p:any)=>p.id===planId?{...p,currentVersion:version}:p),measurementPlanVersions:[...s.measurementPlanVersions,{...previous,id:versionId,planId,version,effectiveFrom:localCalendarDate()}],measurementPlanItems:[...s.measurementPlanItems,...copied,{id:crypto.randomUUID(),planVersionId:versionId,instrumentDefinitionId:definitionId,informant,cadence,intervalDays:null,dueOffsetDays:0,isEnabled:true}]};
   });
  },
  issueMeasurementRequest:async(input:any)=>{
   const definition=state.instrumentDefinitions.find((d:any)=>d.id===input.definitionId&&d.isActive);
   if(!definition||!definition.definition.eligibleInformants.includes(input.informant)||!state.patients.some((p:any)=>p.id===input.patientId))throw new Error('The selected measure or record is unavailable.');
   return append('measurementRequests',{patientId:input.patientId,instrumentKey:definition.key,instrumentVersion:definition.version,instrumentDefinitionId:definition.id,displayName:definition.displayName,respondent:input.informant,status:input.informant==='teacher'?'pending':'issued',requestKind:input.requestKind,planVersionId:null,dueDate:input.dueDate,dueLabel:`Due ${input.dueDate}`,issuedAt:new Date().toISOString(),completedAt:null});
  },
  createPersonalisedGoal:async(input:any)=>append('personalisedGoals',input,{ownerType:'clinician_agreed',status:'active'}),
  recordGoalProgress:async(input:any)=>append('goalProgress',input,{patientId:id}),
  transitionGoalStatus:async(goalId:string,nextStatus:string,reason:string)=>setState((s:any)=>({...s,goalStatusEvents:[...(s.goalStatusEvents??[]),{id:crypto.randomUUID(),goalId,patientId:id,toStatus:nextStatus,reason,createdAt:new Date().toISOString()}]})),
  recordSleepObservation:async(input:any)=>append('sleepObservations',input),
  activateSleepLayer:async(input:any)=>append('sleepLayerActivations',input,{status:'active',governanceSnapshot:{}}),
  recordSleepDiaryEntry:async(input:any)=>{const activation=state.sleepLayerActivations.find((item:any)=>item.id===input.activationId&&item.status==='active');if(!activation)throw new Error('An active sleep diary is required.');return append('sleepDiaryEntries',input,{patientId:activation.patientId});},
  configureChildParticipation:async(input:any)=>{await new Promise(r=>setTimeout(r,500));setState((s:any)=>({...s,childParticipationProfiles:[...s.childParticipationProfiles.filter((p:any)=>p.patientId!==input.patientId),{...input,id:'ux-child-profile',createdAt:new Date().toISOString()}]}));},
  recordChildContribution:async(input:any)=>append('childStructuredContributions',input,{profileId:'ux-child-profile',ageAtContribution:10}),
  applyMeasurementProfileStage:async(planId:string,stageKey:string)=>setState((s:any)=>({...s,measurementPlanVersions:s.measurementPlanVersions.map((v:any)=>v.planId===planId?{...v,stageKey}:v)})),
  setMeasurementPlanStatus:async(planId:string,status:string)=>setState((s:any)=>({...s,measurementPlans:s.measurementPlans.map((p:any)=>p.id===planId?{...p,status}:p)})),
  queueSyntheticReminder:async(requestId:string,kind:string)=>{await new Promise(r=>setTimeout(r,500));await append('auditEvents',{action:'local_reminder_example',requestId,kind});},
  rescheduleMeasurementRequest:async(requestId:string,dueDate:string)=>{await new Promise(r=>setTimeout(r,500));setState((s:any)=>({...s,measurementRequests:s.measurementRequests.map((q:any)=>q.id===requestId?{...q,dueDate,dueLabel:`Due ${dueDate}`} : q)}));},
  cancelMeasurementRequest:async(requestId:string)=>{await new Promise(r=>setTimeout(r,500));setState((s:any)=>({...s,measurementRequests:s.measurementRequests.map((q:any)=>q.id===requestId?{...q,status:'cancelled'} : q)}));},
  recordObservation:async(input:any)=>{await new Promise(r=>setTimeout(r,600));setState((s:any)=>({...s,everydayObservations:[...s.everydayObservations,{...input,id:crypto.randomUUID(),version:1,submittedAt:new Date().toISOString(),sourceKind:'family_entry',sourceRecordKey:'local-only'}]}));},
  recordStrength:async(input:any)=>setState((s:any)=>({...s,strengthReflections:[...s.strengthReflections,{...input,id:crypto.randomUUID(),sourceKind:'family_entry',sourceRecordKey:'local-only'}]})),
  addPatient:async(input:any)=>{const pid=crypto.randomUUID();setState((s:any)=>({...s,patients:[...s.patients,{...input,id:pid,createdAt:new Date().toISOString()}]}));return pid;},
 }),[state,user]);
 const demo=new Proxy(methods,{get:(target,key)=>key in target?Reflect.get(target,key):async()=>{throw new Error('This local UX sandbox has no connected backend.');}});
 return <context.Provider value={demo}>{children}</context.Provider>;
}
export function useDemo(){return useContext(context);}
if (!window.location.hash) window.history.replaceState(null,'',"#/home");
