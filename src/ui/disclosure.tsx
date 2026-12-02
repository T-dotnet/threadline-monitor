import { forwardRef, type DetailsHTMLAttributes } from "react";
import { cn } from "./utils";

/** Native disclosure with the same divider surface as every other content section. */
export const Disclosure = forwardRef<HTMLDetailsElement, DetailsHTMLAttributes<HTMLDetailsElement>>(
  ({ className, ...props }, ref) => <details ref={ref} data-ui="disclosure" className={cn("min-w-0 border-t border-divider py-4", className)} {...props} />,
);
Disclosure.displayName = "Disclosure";
