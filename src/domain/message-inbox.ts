import type { DemoState, Patient } from "./model";

/** Restrict the aggregate inbox to the caller's already-authorised client list. */
export function clinicianMessageInbox(state: DemoState, userId: string, patients: readonly Patient[]) {
  const allowed = new Map(patients.map((patient) => [patient.id, patient]));
  return state.careCommunicationThreads.filter((thread) => allowed.has(thread.patientId)).map((thread) => {
    const entries = state.careCommunicationEntries.filter((entry) => entry.threadId === thread.id && (!entry.patientId || entry.patientId === thread.patientId))
      .sort((a, b) => a.createdAt.localeCompare(b.createdAt) || a.id.localeCompare(b.id));
    const received = entries.filter((entry) => entry.authorId !== userId).at(-1);
    const readThroughAt = (state.messageReadReceipts ?? []).filter((receipt) => receipt.threadId === thread.id && receipt.userId === userId)
      .reduce((latest, receipt) => receipt.readThroughAt > latest ? receipt.readThroughAt : latest, "");
    return { thread, patient: allowed.get(thread.patientId)!, entries, unread: Boolean(received && readThroughAt < received.createdAt), latestAt: entries.at(-1)?.createdAt ?? thread.updatedAt ?? thread.createdAt ?? "" };
  }).sort((a, b) => b.latestAt.localeCompare(a.latestAt) || a.thread.id.localeCompare(b.thread.id));
}
