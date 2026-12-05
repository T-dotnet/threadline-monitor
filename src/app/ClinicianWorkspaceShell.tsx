import { BookOpen, ChevronDown, ChevronLeft, ChevronRight, CircleHelp, Home, LogOut, Menu, MessageSquareText, Settings, Users, X } from "lucide-react";
import { useEffect, useRef, useState, type MouseEvent, type ReactNode } from "react";
import { ThreadlineLogo } from "../ui/brand";
import { Button } from "../ui/button";
import { Disclosure } from "../ui/disclosure";
import { Select } from "../ui/input";
import { useDemo } from "./use-demo";
import { homeLocation, locationHref, type AppLocation, type SettingsSection } from "./app-navigation";
import type { AppPage } from "./Shell";

export function ClinicianWorkspaceShell({ page, onNavigate, location, onLocationChange, children }: {
  page: AppPage; onNavigate(page: AppPage): void; location?: AppLocation;
  onLocationChange?(next: AppLocation): void; children: ReactNode;
}) {
  const { state, store, user, signOut } = useDemo();
  const [collapsed, setCollapsed] = useState(true);
  const [menuOpen, setMenuOpen] = useState(false);
  const menu = useRef<HTMLButtonElement>(null);
  const wasMenuOpen = useRef(false);
  useEffect(() => {
    if (wasMenuOpen.current && !menuOpen) menu.current?.focus();
    wasMenuOpen.current = menuOpen;
  }, [menuOpen]);
  const sidebar = useRef<HTMLElement>(null);
  const account = useRef<HTMLDetailsElement>(null);
  useEffect(() => {
    const close = (event: KeyboardEvent) => { if (event.key === "Escape") { setMenuOpen(false); if (account.current?.open) { account.current.open = false; account.current.querySelector("summary")?.focus(); } } };
    const outside = (event: PointerEvent) => { if (account.current && !account.current.contains(event.target as Node)) account.current.open = false; };
    document.addEventListener("keydown", close); document.addEventListener("pointerdown", outside);
    if (menuOpen) sidebar.current?.querySelector<HTMLElement>("a, button")?.focus();
    const previous = document.body.style.overflow;
    if (menuOpen) document.body.style.overflow = "hidden";
    return () => { document.removeEventListener("keydown", close); document.removeEventListener("pointerdown", outside); document.body.style.overflow = previous; };
  }, [menuOpen]);
  useEffect(() => { setMenuOpen(false); if (account.current) account.current.open = false; }, [location]);
  useEffect(() => {
    const media = window.matchMedia("(min-width: 960px)");
    const resize = () => { if (media.matches) setMenuOpen(false); };
    media.addEventListener("change", resize); return () => media.removeEventListener("change", resize);
  }, []);
  if (!user) return null;
  const patients = store.accessiblePatients(state, user);
  const patient = patients.find((item) => item.id === location?.patientId);
  const settings = (section: SettingsSection = "account"): AppLocation => ({ ...homeLocation, page: "settings", settingsSection: section });
  const activeSection = page === "settings" ? location?.settingsSection ?? "account" : undefined;
  function follow(event: MouseEvent<HTMLAnchorElement>, next: AppLocation) {
    if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey || event.button !== 0) return;
    event.preventDefault(); setMenuOpen(false);
    if (onLocationChange) onLocationChange(next); else onNavigate(next.page);
  }
  function navItem(label: string, Icon: typeof Home, next: AppLocation, active: boolean) {
    return <a href={locationHref(next)} onClick={(event) => follow(event, next)} aria-label={label} title={collapsed ? label : undefined} aria-current={active ? "page" : undefined}><Icon aria-hidden="true" /><span className="clinician-nav-label">{label}</span></a>;
  }
  return <div className="clinician-workspace" data-collapsed={collapsed} data-menu-open={menuOpen}>
    <a className="clinician-skip-link" href="#clinician-content" onClick={(event) => { event.preventDefault(); const main = document.querySelector<HTMLElement>("main"); if (main) { main.tabIndex = -1; main.focus(); } }}>Skip to content</a>
    {menuOpen ? <button type="button" className="clinician-menu-backdrop" aria-label="Close navigation" onClick={() => { setMenuOpen(false); }} /> : null}
    <aside ref={sidebar} id="clinician-sidebar" className="clinician-sidebar" aria-label="Clinician workspace" role={menuOpen ? "dialog" : undefined} aria-modal={menuOpen || undefined} onKeyDown={(event) => {
      if (!menuOpen || event.key !== "Tab") return;
      const controls = Array.from(event.currentTarget.querySelectorAll<HTMLElement>("a, button")).filter((item) => item.getClientRects().length);
      const first = controls[0], last = controls.at(-1);
      if (event.shiftKey && document.activeElement === first) { event.preventDefault(); last?.focus(); }
      else if (!event.shiftKey && document.activeElement === last) { event.preventDefault(); first?.focus(); }
    }}>
      <a className="clinician-brand" aria-label="Threadline home" href="#/home" onClick={(event) => follow(event, homeLocation)}><ThreadlineLogo mark={collapsed && !menuOpen} className={collapsed && !menuOpen ? "clinician-brand-mark" : undefined} /></a>
      <button type="button" className="clinician-sidebar-collapse" aria-label={collapsed ? "Expand sidebar" : "Collapse sidebar"} aria-expanded={!collapsed} onClick={() => setCollapsed(!collapsed)}>{collapsed ? <ChevronRight /> : <ChevronLeft />}</button>
      <button type="button" className="clinician-icon-button clinician-menu-close" aria-label="Close navigation" onClick={() => { setMenuOpen(false); }}><X /></button>
      <div className="clinician-sidebar-body">
      <nav className="clinician-primary-navigation" aria-label="Main navigation">
        {navItem("Home", Home, homeLocation, page === "home")}
        {navItem("Clients", Users, { ...homeLocation, page: "patients" }, page === "patients")}
        {navItem("Messages", MessageSquareText, { ...homeLocation, page: "messages" }, page === "messages")}
      </nav>
      <nav className="clinician-utility-navigation" aria-label="Resources and account">
        {navItem("Evidence Library", BookOpen, settings("evidence"), activeSection === "evidence")}
        {navItem("Help and support", CircleHelp, settings("support"), activeSection === "support")}
        <div className="clinician-nav-divider" />
        {navItem("Settings", Settings, settings(), page === "settings" && !["support", "evidence", "legal"].includes(activeSection ?? ""))}
      </nav>
      </div>
    </aside>
    <div className="clinician-workspace-main" inert={menuOpen || undefined}>
      <header className="clinician-topbar">
        <button ref={menu} type="button" className="clinician-icon-button clinician-mobile-menu" aria-label="Open clinician navigation" aria-controls="clinician-sidebar" aria-expanded={menuOpen} onClick={() => setMenuOpen(true)}><Menu /></button>
        <label className="family-profile-switcher clinician-profile-switcher"><span className="family-profile-avatar" aria-hidden="true">{patient ? patient.givenName.slice(0, 1) : <Users className="size-4" />}</span><span className="family-profile-copy"><Select aria-label="Switch client" value={patient?.id ?? ""} disabled={!patients.length || !onLocationChange} onChange={(event) => onLocationChange?.({ ...homeLocation, page: "patients", patientId: event.target.value, panel: patient ? location?.panel ?? "overview" : "overview" })}><option value="" disabled>{patients.length ? "Select client" : "No clients yet"}</option>{patients.map((item) => <option key={item.id} value={item.id}>{item.givenName}</option>)}</Select><span className="family-profile-caption">{patient ? `Age ${patient.age}` : "Clinician workspace"}</span></span></label>
        <div className="clinician-topbar-tools">
          <a className="clinician-icon-button clinician-resources-shortcut" aria-label="Open Evidence Library" title="Evidence Library" href={locationHref(settings("evidence"))} onClick={(event) => follow(event, settings("evidence"))}><BookOpen /></a>
          <Disclosure ref={account} className="clinician-account border-0 py-0" onBlur={(event) => { if (!event.currentTarget.contains(event.relatedTarget as Node | null)) event.currentTarget.open = false; }}>
            <summary className="clinician-account-trigger" aria-label={`Account: ${user.displayName}`}><span className="clinician-account-avatar">{(user.givenName || user.displayName).slice(0, 1)}</span><ChevronDown className="clinician-account-chevron" aria-hidden="true" /></summary>
            <div className="clinician-account-menu"><p className="font-semibold text-heading">{user.displayName}</p><p className="mt-1 text-xs text-text-secondary">Synthetic clinician workspace</p><a className="clinician-account-settings" href={locationHref(settings())} onClick={(event) => follow(event, settings())}><Settings className="size-4" />Account settings</a><a className="clinician-account-settings" href={locationHref(settings("legal"))} onClick={(event) => follow(event, settings("legal"))}>Legal and policies</a><Button variant="ghost" onClick={() => void signOut()}><LogOut className="size-4" />Sign out</Button></div>
          </Disclosure>
        </div>
      </header>
      {children}
    </div>
    <nav className="clinician-mobile-navigation" aria-label="Clinician shortcuts" inert={menuOpen || undefined}>
      {navItem("Home", Home, homeLocation, page === "home")}
      {navItem("Clients", Users, { ...homeLocation, page: "patients" }, page === "patients")}
        {navItem("Messages", MessageSquareText, { ...homeLocation, page: "messages" }, page === "messages")}
      {navItem("Settings", Settings, settings(), page === "settings")}
    </nav>
  </div>;
}
