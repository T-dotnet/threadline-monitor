/* Adapted from Navigator packages/ui/src/button.tsx at commit 692f4468. */
import { forwardRef, type AnchorHTMLAttributes, type ButtonHTMLAttributes } from "react";
import { cn } from "./utils";

type Variant = "brand" | "secondary" | "ghost" | "link" | "danger";

export interface ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: Variant;
  fullWidth?: boolean;
}

const variants: Record<Variant, string> = {
  brand: "bg-primary text-white hover:bg-heading",
  secondary: "border border-divider bg-surface text-heading hover:bg-primary-light",
  ghost: "bg-transparent text-heading hover:bg-primary-light",
  link: "min-h-0 rounded-none bg-transparent p-0 font-normal text-link underline underline-offset-4 hover:no-underline",
  danger: "bg-error text-white hover:opacity-90",
};

function controlClassName(variant: Variant, fullWidth: boolean, className?: string) {
  return cn(
    "inline-flex min-h-11 min-w-0 max-w-full items-center justify-center gap-field rounded-control px-4 py-2 text-sm font-semibold whitespace-normal transition-colors disabled:cursor-not-allowed disabled:opacity-50 [&>svg]:shrink-0",
    variants[variant], fullWidth && "w-full", className,
  );
}

export const Button = forwardRef<HTMLButtonElement, ButtonProps>(
  ({ className, variant = "brand", fullWidth = false, type = "button", ...props }, ref) => (
    <button
      ref={ref}
      type={type}
      data-ui="button"
      data-variant={variant}
      className={controlClassName(variant, fullWidth, className)}
      {...props}
    />
  ),
);
Button.displayName = "Button";

/** Navigation actions retain native link behavior and the shared control styling. */
export const ButtonLink = forwardRef<HTMLAnchorElement, AnchorHTMLAttributes<HTMLAnchorElement> & { variant?: Variant; fullWidth?: boolean }>(
  ({ className, variant = "secondary", fullWidth = false, ...props }, ref) => <a ref={ref} data-ui="button" data-variant={variant} className={controlClassName(variant, fullWidth, className)} {...props} />,
);
ButtonLink.displayName = "ButtonLink";
