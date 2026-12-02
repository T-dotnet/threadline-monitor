import type { Meta, StoryObj } from "@storybook/react-vite";
import { useState } from "react";
import { Modal } from "../ui/modal";
import { Button } from "../ui/button";
import { Input, Textarea } from "../ui/input";
import { FormField } from "../ui/form";

const meta = { title: "Components/Modal", tags: ["autodocs"], parameters: { layout: "fullscreen" } } satisfies Meta;
export default meta;
type Story = StoryObj<typeof meta>;
function ModalExample({ initiallyOpen = false, busy = false }: { initiallyOpen?: boolean; busy?: boolean }) {
  const [open, setOpen] = useState(initiallyOpen);
  const [saved, setSaved] = useState(false);
  return <div className="p-6"><Button onClick={() => { setOpen(true); setSaved(false); }}>Open editing dialog</Button>{saved ? <p role="status" className="mt-4">Synthetic preview saved locally.</p> : null}{open ? <Modal title="Add a note" context="Synthetic component preview" description="Editing, keyboard focus, protected dismissal and action placement use the master dialog." busy={busy} onClose={() => setOpen(false)} footer={(requestClose) => <><Button disabled={busy} onClick={() => { setSaved(true); setOpen(false); }}>Save note</Button><Button disabled={busy} variant="secondary" onClick={requestClose}>Cancel</Button></>}><div className="space-y-5"><FormField label="Title" required><Input required defaultValue="" disabled={busy} /></FormField><FormField label="Note"><Textarea disabled={busy} /></FormField></div></Modal> : null}</div>;
}
export const Closed: Story = { render: () => <ModalExample /> };
export const Editing: Story = { render: () => <ModalExample initiallyOpen /> };
export const Busy: Story = { render: () => <ModalExample initiallyOpen busy /> };
