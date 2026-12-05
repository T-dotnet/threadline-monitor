import type { Ref } from "react";
import { ActionNotice } from "../ui/action-notice";
import { cn } from "../ui/utils";

export function CareSetupNotice({ pendingItems, onContinue, triggerRef, className }: { pendingItems: string[]; onContinue(): void; triggerRef?: Ref<HTMLButtonElement>; className?: string }) {
  if (pendingItems.length === 0) return null;
  return <ActionNotice label="Complete care setup" title="Care setup is incomplete" description="Review the remaining settings to complete care setup."
    actionPlacement="after-description" actionLabel="Complete setup" onAction={onContinue} triggerRef={triggerRef} className={cn("mt-5 md:w-3/5", className)} />;
}
