import { PageHeader } from "../ui/section";
import { SideMenuLayout } from "../ui/side-menu-layout";
import { type SharingSection } from "./app-navigation";
import { CareCommunication, ResourceLibrary } from "./FamilyClinicianPanels";
import { CareTeam, Profile } from "./PatientWorkspace";
import { CareModeTransitionPanel } from "./GoalD2Panels";
import { ConnectedProductsPanel } from "./ConnectedProductsPanel";

const sections = [
  { value: "messages", label: "Messages" },
  { value: "resources", label: "Resources" },
  { value: "connections", label: "Connected products" },
  { value: "permissions", label: "Care team and access" },
] as const;

export function FamilySharingWorkspace({ patientId, section, onChange, href }: { patientId: string; section: SharingSection; onChange(section: SharingSection): void; href(section: SharingSection): string }) {
  return <SideMenuLayout title="Sharing" showTitle={false} showGroupLabels={false} value={section} onChange={onChange} groups={[{ label: "Sharing sections", items: sections.map((item) => ({ ...item, href: href(item.value) })) }]} contentLabel="Family sharing">
    {section === "messages" ? <CareCommunication patientId={patientId} appearance="page" showReadState /> : null}
    {section === "resources" ? <ResourceLibrary patientId={patientId} appearance="page" /> : null}
    {section === "connections" ? <ConnectedProductsPanel patientId={patientId} appearance="page" /> : null}
    {section === "permissions" ? <><PageHeader level={2} title="Care team and access" description="See who is connected to this child's record and manage your family's sharing permissions." /><div className="space-y-8"><CareTeam patientId={patientId} /><Profile patientId={patientId} /><CareModeTransitionPanel patientId={patientId} /></div></> : null}
  </SideMenuLayout>;
}
