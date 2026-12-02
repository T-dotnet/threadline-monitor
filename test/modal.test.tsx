import { act, fireEvent, render, screen } from "@testing-library/react";
import { useState } from "react";
import { afterEach, describe, expect, it, vi } from "vitest";
import { beforeAppNavigation } from "../src/app/app-navigation";
import { Modal } from "../src/ui/modal";

afterEach(() => vi.restoreAllMocks());

function Example() {
  const [open, setOpen] = useState(false);
  return <><button onClick={() => setOpen(true)}>Add information</button>{open ? <Modal title="Clinical information" onClose={() => setOpen(false)}><form onSubmit={(event) => event.preventDefault()}><label>Title<input name="title" /></label><button type="submit">Save</button></form></Modal> : null}</>;
}

describe("Care editing modal", () => {
  it("focuses the first field, traps the last control and restores its trigger", () => {
    const { container } = render(<Example />);
    const trigger = screen.getByRole("button", { name: "Add information" });
    trigger.focus();
    fireEvent.click(trigger);
    expect(screen.getByRole("textbox", { name: "Title" })).toHaveFocus();
    expect(container.inert).toBe(true);
    expect(document.body.style.overflow).toBe("hidden");
    screen.getByRole("button", { name: "Save" }).focus();
    fireEvent.keyDown(document, { key: "Tab" });
    expect(screen.getByRole("button", { name: "Close dialog" })).toHaveFocus();
    fireEvent.keyDown(document, { key: "Escape" });
    expect(screen.queryByRole("dialog")).not.toBeInTheDocument();
    expect(container.inert).not.toBe(true);
    expect(trigger).toHaveFocus();
    expect(document.body.style.overflow).toBe("");
  });

  it("restores the page when navigation removes both nested dialogs together", () => {
    function NestedExample({ active }: { active: boolean }) {
      const [open, setOpen] = useState(false);
      const [estimateOpen, setEstimateOpen] = useState(false);
      return <>
        <button onClick={() => setOpen(true)}>Questionnaires</button>
        {active && open ? <>
          <Modal title="Questionnaires" onClose={() => setOpen(false)}>
            <button onClick={() => setEstimateOpen(true)}>View time estimate</button>
          </Modal>
          {estimateOpen ? <Modal title="Estimated completion time" onClose={() => setEstimateOpen(false)}><p>About 9 minutes</p></Modal> : null}
        </> : null}
      </>;
    }
    const view = render(<NestedExample active />);
    const trigger = screen.getByRole("button", { name: "Questionnaires" });
    trigger.focus();
    fireEvent.click(trigger);
    fireEvent.click(screen.getByRole("button", { name: "View time estimate" }));
    expect(screen.getByRole("dialog", { name: "Estimated completion time" })).toBeInTheDocument();
    expect(view.container.inert).toBe(true);
    expect(document.body.style.overflow).toBe("hidden");

    view.rerender(<NestedExample active={false} />);

    expect(screen.queryByRole("dialog")).not.toBeInTheDocument();
    expect(view.container.inert).not.toBe(true);
    expect(document.body.style.overflow).toBe("");
    expect(trigger).toHaveFocus();
  });

  it("keeps changed input mounted through discard confirmation", () => {
    render(<Example />);
    fireEvent.click(screen.getByRole("button", { name: "Add information" }));
    const input = screen.getByRole("textbox", { name: "Title" });
    fireEvent.change(input, { target: { value: "A synthetic record" } });
    fireEvent.click(screen.getByRole("button", { name: "Close dialog" }));
    expect(screen.getByRole("button", { name: "Keep editing" })).toHaveFocus();
    expect(input).toHaveValue("A synthetic record");
    fireEvent.click(screen.getByRole("button", { name: "Keep editing" }));
    expect(input).toBeVisible();
    expect(input).toHaveFocus();
    fireEvent.keyDown(document, { key: "Escape" });
    fireEvent.click(screen.getByRole("button", { name: "Discard changes" }));
    expect(screen.queryByRole("dialog")).not.toBeInTheDocument();
  });

  it("blocks busy dismissal and navigation without inferring save success", () => {
    const close = vi.fn();
    const navigateAway = vi.fn();
    const confirm = vi.spyOn(window, "confirm").mockReturnValue(false);
    const view = render(<Modal title="Edit record" onClose={close} onNavigateAway={navigateAway} busy dirty><input aria-label="Title" defaultValue="Pending synthetic draft" /></Modal>);
    expect(screen.getByRole("button", { name: "Close dialog" })).toBeDisabled();
    fireEvent.keyDown(document, { key: "Escape" });
    const busyNavigation = new Event(beforeAppNavigation, { cancelable: true });
    expect(window.dispatchEvent(busyNavigation)).toBe(false);
    expect(confirm).not.toHaveBeenCalled();
    expect(close).not.toHaveBeenCalled();
    expect(navigateAway).not.toHaveBeenCalled();
    expect(screen.getByRole("dialog")).toBeInTheDocument();
    expect(screen.getByRole("textbox")).toHaveValue("Pending synthetic draft");
    view.rerender(<Modal title="Edit record" onClose={close} onNavigateAway={navigateAway} dirty><input aria-label="Title" defaultValue="Pending synthetic draft" /></Modal>);
    expect(window.dispatchEvent(new Event(beforeAppNavigation, { cancelable: true }))).toBe(false);
    expect(confirm).toHaveBeenCalledOnce();
    expect(close).not.toHaveBeenCalled();
    expect(navigateAway).not.toHaveBeenCalled();
    expect(screen.getByRole("textbox")).toHaveValue("Pending synthetic draft");
    fireEvent.keyDown(document, { key: "Escape" });
    expect(screen.getByRole("button", { name: "Keep editing" })).toBeInTheDocument();
  });

  it("dismisses accepted navigation through its own callback and preserves a cancelled dirty form", () => {
    const close = vi.fn();
    const navigateAway = vi.fn();
    const confirm = vi.spyOn(window, "confirm").mockReturnValue(false);
    function NavigationExample() {
      const [open, setOpen] = useState(true);
      return open ? <Modal title="Edit record" onClose={close} onNavigateAway={() => { navigateAway(); setOpen(false); }}><input aria-label="Title" /></Modal> : <p>Destination care view</p>;
    }
    render(<NavigationExample />);
    fireEvent.change(screen.getByRole("textbox"), { target: { value: "Unsaved synthetic observation" } });
    let allowed = true;
    act(() => { allowed = window.dispatchEvent(new Event(beforeAppNavigation, { cancelable: true })); });
    expect(allowed).toBe(false);
    expect(screen.getByRole("dialog")).toBeInTheDocument();
    expect(screen.getByRole("textbox")).toHaveValue("Unsaved synthetic observation");
    expect(navigateAway).not.toHaveBeenCalled();
    confirm.mockReturnValue(true);
    act(() => { allowed = window.dispatchEvent(new Event(beforeAppNavigation, { cancelable: true })); });
    expect(allowed).toBe(true);
    expect(navigateAway).toHaveBeenCalledOnce();
    expect(close).not.toHaveBeenCalled();
    expect(screen.queryByRole("dialog")).not.toBeInTheDocument();
    expect(screen.getByText("Destination care view")).toBeInTheDocument();
  });

  it("closes a pristine modal on accepted navigation using the close fallback", () => {
    render(<Example />);
    fireEvent.click(screen.getByRole("button", { name: "Add information" }));
    let allowed = false;
    act(() => { allowed = window.dispatchEvent(new Event(beforeAppNavigation, { cancelable: true })); });
    expect(allowed).toBe(true);
    expect(screen.queryByRole("dialog")).not.toBeInTheDocument();
  });

  it("clears internal dirty state only on an explicit reset", () => {
    const close = vi.fn();
    const view = render(<Modal title="Edit record" onClose={close} resetKey={0}><input aria-label="Title" /></Modal>);
    fireEvent.change(screen.getByRole("textbox"), { target: { value: "Saved by the caller" } });
    view.rerender(<Modal title="Edit record" onClose={close} resetKey={1}><input aria-label="Title" /></Modal>);
    fireEvent.keyDown(document, { key: "Escape" });
    expect(close).toHaveBeenCalledOnce();
    expect(screen.queryByRole("button", { name: "Keep editing" })).not.toBeInTheDocument();
  });

  it("guards back navigation and releases only the confirmed discard action", () => {
    const close = vi.fn();
    const confirm = vi.spyOn(window, "confirm");
    const back = vi.fn(() => window.dispatchEvent(new Event(beforeAppNavigation, { cancelable: true })));
    const view = render(<Modal title="Edit settings" onClose={close} backAction={{ label: "Back to care setup", onBack: back }}><input aria-label="Title" /></Modal>);
    fireEvent.change(screen.getByRole("textbox"), { target: { value: "Unsaved synthetic setting" } });
    expect(close).not.toHaveBeenCalled();
    fireEvent.click(screen.getByRole("button", { name: "Back to care setup" }));
    expect(close).not.toHaveBeenCalled();
    expect(back).not.toHaveBeenCalled();
    fireEvent.click(screen.getByRole("button", { name: "Keep editing" }));
    expect(close).not.toHaveBeenCalled();
    expect(screen.getByRole("textbox")).toHaveValue("Unsaved synthetic setting");
    fireEvent.click(screen.getByRole("button", { name: "Back to care setup" }));
    expect(close).not.toHaveBeenCalled();
    fireEvent.click(screen.getByRole("button", { name: "Discard changes" }));
    expect(back).toHaveReturnedWith(true);
    expect(close).not.toHaveBeenCalled();
    expect(confirm).not.toHaveBeenCalled();
    view.rerender(<Modal title="Edit settings" onClose={close} busy backAction={{ label: "Back to care setup", onBack: back }}><input aria-label="Title" /></Modal>);
    expect(screen.getByRole("button", { name: "Back to care setup" })).toBeDisabled();
    fireEvent.click(screen.getByRole("button", { name: "Back to care setup" }));
    expect(back).toHaveBeenCalledOnce();
  });
});
