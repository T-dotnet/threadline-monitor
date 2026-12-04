import { homeLocation, type AppLocation } from "./app-navigation";

export type FamilySection = "home" | "understanding" | "story" | "questionnaires" | "priorities" | "reviews" | "sharing";

export function familySection(location: AppLocation): FamilySection {
  if (location.familyView) return location.familyView;
  if (!location.patientId || location.panel === "overview") return "home";
  if (location.panel === "evidence") return "questionnaires";
  if (location.panel === "sharing") return "sharing";
  return "story";
}

export function familyLocation(patientId: string, section: FamilySection): AppLocation {
  const panel = section === "questionnaires" ? "evidence" : section === "sharing" ? "sharing" : section === "home" || section === "understanding" ? "overview" : section === "priorities" ? "care" : section === "reviews" ? "reports" : "story";
  return { ...homeLocation, patientId, family: true, panel, ...(["understanding", "priorities", "reviews"].includes(section) ? { familyView: section as "understanding" | "priorities" | "reviews" } : {}), ...(section === "sharing" ? { sharingSection: "messages" as const } : {}) };
}
