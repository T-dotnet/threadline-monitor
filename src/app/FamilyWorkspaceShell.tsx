import { BookOpen, ChevronDown, ChevronLeft, ChevronRight, ClipboardList, Home, Info, LineChart, ListTodo, LogOut, Menu, MessageCircle, NotebookPen, Settings, Users, X } from "lucide-react";
import { createContext, useEffect, useRef, useState, type MouseEvent, type ReactNode } from "react";
import { ThreadlineLogo } from "../ui/brand";
import { Button } from "../ui/button";
import { Disclosure } from "../ui/disclosure";
import { Select } from "../ui/input";
import { homeLocation, locationHref, type AppLocation } from "./app-navigation";
import { familyLocation, familySection, type FamilySection } from "./family-navigation";
import { useDemo } from "./use-demo";

export const FamilyLayoutContext = createContext(false);

const destinations = [
  { value: "home", label: "Overview", icon: Home },
  { value: "questionnaires", label: "Questionnaires", icon: ClipboardList },
  { value: "understanding", label: "Understanding", icon: Info },
  { value: "priorities", label: "Priorities", icon: ListTodo },
  { value: "reviews", label: "Reviews", icon: LineChart },
  { value: "story", label: "Story", icon: NotebookPen },
  { value: "sharing", label: "Sharing", icon: Users },
] as const;

export function FamilyWorkspaceShell({ location, onLocationChange, children }: { location: AppLocation; onLocationChange(next: AppLocation): void; children: ReactNode }) {
  const { state, store, user, signOut } = useDemo();
  const [collapsed, setCollapsed] = useState(false);
  const [menuOpen, setMenuOpen] = useState(false);
  const account = useRef<HTMLDetailsElement>(null);
  const menu = useRef<HTMLButtonElement>(null);
  const sidebar = useRef<HTMLElement>(null);
  useEffect(() => { if (menuOpen) sidebar.current?.querySelector<HTMLElement>("a")?.focus(); }, [menuOpen]);
  useEffect(() => {
    function close(event: PointerEvent) { if (account.current && !account.current.contains(event.target as Node)) account.current.open = false; }
    function escape(event: KeyboardEvent) { if (event.key === "Escape") { setMenuOpen(false); if (account.current) account.current.open = false; menu.current?.focus(); } }
    document.addEventListener("pointerdown", close);
    document.addEventListener("keydown", escape);
    return () => { document.removeEventListener("pointerdown", close); document.removeEventListener("keydown", escape); };
  }, []);
  if (!user) return null;
  const accountName = user.displayName?.trim() || "Family account";
  const patients = store.accessiblePatients(state, user);
  const patient = patients.find((item) => item.id === location.patientId) ?? patients[0];
  const active = location.page === "settings" ? "settings" : familySection(location);
  const relationship = state.relationships.find((item) => item.patientId === patient?.id && item.status === "active" && ["lead_clinician", "clinician"].includes(item.role));
  const unread = state.careCommunicationThreads.filter((thread) => {
    if (thread.patientId !== patient?.id || thread.status !== "open") return false;
    const latest = state.careCommunicationEntries.filter((entry) => entry.threadId === thread.id && entry.authorId !== user.id).sort((a, b) => a.createdAt.localeCompare(b.createdAt)).at(-1);
    const receipt = state.messageReadReceipts?.find((item) => item.threadId === thread.id && item.userId === user.id);
    return latest && (!receipt || receipt.readThroughAt < latest.createdAt);
  }).length;
  const destination = (section: FamilySection) => patient ? familyLocation(patient.id, section) : { ...homeLocation };
  function follow(event: MouseEvent<HTMLAnchorElement>, next: AppLocation) {
    if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey || event.button !== 0) return;
    event.preventDefault(); onLocationChange(next); setMenuOpen(false);
  }
  function link(section: FamilySection) { const next = destination(section); return { href: locationHref(next), onClick: (event: MouseEvent<HTMLAnchorElement>) => follow(event, next) }; }
  const settings = { ...homeLocation, page: "settings" as const };
  const resources = { ...destination("sharing"), sharingSection: "resources" as const };

  return <FamilyLayoutContext.Provider value={true}><div className="family-workspace" data-collapsed={collapsed} data-menu-open={menuOpen}>
    <a className="family-skip-link" href={locationHref(location)} onClick={(event) => { event.preventDefault(); const target = document.getElementById("family-content") ?? document.querySelector("main"); if (target) { target.tabIndex = -1; target.focus(); } }}>Skip to family content</a>
    {menuOpen ? <button type="button" className="family-menu-backdrop" aria-label="Close family menu" onClick={() => { setMenuOpen(false); menu.current?.focus(); }} /> : null}
    <aside ref={sidebar} id="family-sidebar-menu" className="family-sidebar" aria-label="Family workspace" role={menuOpen ? "dialog" : undefined} aria-modal={menuOpen ? true : undefined} onKeyDown={(event) => {
      if (!menuOpen || event.key !== "Tab") return;
      const controls = Array.from(event.currentTarget.querySelectorAll<HTMLElement>("a, button")).filter((element) => element.getClientRects().length > 0);
      const first = controls[0], last = controls.at(-1);
      if (event.shiftKey && document.activeElement === first) { event.preventDefault(); last?.focus(); }
      else if (!event.shiftKey && document.activeElement === last) { event.preventDefault(); first?.focus(); }
    }}>
      <a {...link("home")} className="family-sidebar-brand" aria-label="Threadline home"><ThreadlineLogo /></a>
      <button type="button" className="family-sidebar-collapse" aria-label={collapsed ? "Expand sidebar" : "Collapse sidebar"} aria-expanded={!collapsed} onClick={() => setCollapsed(!collapsed)}>{collapsed ? <ChevronRight /> : <ChevronLeft />}</button>
      <button type="button" className="family-menu-close family-icon-button" aria-label="Close navigation" onClick={() => { setMenuOpen(false); menu.current?.focus(); }}><X /></button>
      <nav aria-label="Family views" className="family-sidebar-navigation">
        {destinations.map(({ value, label, icon: Icon }) => <a key={value} {...link(value)} aria-current={active === value ? "page" : undefined} aria-label={value === "sharing" && unread ? `Sharing ${unread} unread ${unread === 1 ? "message" : "messages"}` : label} title={collapsed ? label : undefined} className={value === "story" ? "family-navigation-divider" : undefined}><Icon aria-hidden="true" /><span className="family-sidebar-label">{label}</span>{value === "sharing" && unread ? <span className="family-unread-count" aria-hidden="true">{unread}</span> : null}</a>)}
      </nav>
      <a href={locationHref(settings)} onClick={(event) => follow(event, settings)} aria-current={active === "settings" ? "page" : undefined} className="family-sidebar-settings"><Settings aria-hidden="true" /><span className="family-sidebar-label">Settings</span></a>
    </aside>
    <div className="family-workspace-main" inert={menuOpen || undefined}>
      <header className="family-topbar">
        <button ref={menu} type="button" className="family-mobile-menu family-icon-button" aria-label="Open family navigation" aria-controls="family-sidebar-menu" aria-expanded={menuOpen} onClick={() => setMenuOpen(!menuOpen)}><Menu /></button>
        {patient ? <label className="family-profile-switcher"><span className="family-profile-avatar" aria-hidden="true">{patient.givenName.slice(0, 1)}</span><span className="family-profile-copy"><Select aria-label="Switch child profile" value={patient.id} onChange={(event) => onLocationChange(familyLocation(event.target.value, "home"))}>{patients.map((item) => <option key={item.id} value={item.id}>{item.givenName}</option>)}</Select><span className="family-profile-caption">{relationship ? "Care team connected" : "Your family record"}</span></span></label> : <ThreadlineLogo className="w-32" />}
        <div className="family-topbar-tools">
          <a href={locationHref(resources)} onClick={(event) => follow(event, resources)} className="family-icon-button family-resource-shortcut" aria-label="Open family resources" title="Resources"><BookOpen /></a>
          <a {...link("story")} className="family-icon-button family-story-shortcut" aria-label="Open family story" title="Story"><NotebookPen /></a>
          <a {...link("sharing")} className="family-icon-button" aria-label={unread ? `Messages, ${unread} unread` : "Messages"} title="Messages"><MessageCircle />{unread ? <span className="family-notification-dot" /> : null}</a>
          <Disclosure ref={account} className="family-account border-0 py-0" onBlur={(event) => { if (!event.currentTarget.contains(event.relatedTarget as Node | null)) event.currentTarget.open = false; }}><summary aria-label={`Account: ${accountName}`} className="family-account-avatar">{accountName.slice(0, 1)}<ChevronDown className="sr-only" /></summary><div className="family-account-menu"><p className="font-semibold text-heading">{accountName}</p><p className="mt-1 text-xs text-text-secondary">Synthetic family workspace</p><a href={locationHref(settings)} onClick={(event) => follow(event, settings)} className="mt-4 flex min-h-11 items-center gap-2 text-sm text-heading"><Settings className="size-4" />Account settings</a><Button variant="ghost" onClick={() => void signOut()}><LogOut className="size-4" />Sign out</Button></div></Disclosure>
        </div>
      </header>
      {children}
    </div>
    <nav className="family-mobile-navigation" aria-label="Family shortcuts" inert={menuOpen || undefined}>{destinations.filter((item) => ["home", "understanding", "questionnaires", "sharing"].includes(item.value)).map(({ value, label, icon: Icon }) => <a key={value} {...link(value)} aria-current={active === value ? "page" : undefined}><Icon aria-hidden="true" /><span>{value === "home" ? "Home" : label}</span></a>)}<button type="button" aria-label="More family pages" aria-expanded={menuOpen} onClick={() => setMenuOpen(!menuOpen)}><Menu aria-hidden="true" /><span>More</span></button></nav>
  </div></FamilyLayoutContext.Provider>;
}
