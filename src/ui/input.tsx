import { forwardRef, type InputHTMLAttributes, type SelectHTMLAttributes, type TextareaHTMLAttributes } from "react";
import { cn } from "./utils";

export const Input = forwardRef<HTMLInputElement, InputHTMLAttributes<HTMLInputElement>>(
  ({ className, ...props }, ref) => (
    <input
      data-ui="input"
      ref={ref}
      className={cn("min-h-11 w-full min-w-0 max-w-full rounded-control border border-field bg-surface px-3 py-2.5 text-sm font-normal text-text-primary placeholder:text-text-secondary disabled:cursor-not-allowed disabled:opacity-60", className)}
      {...props}
    />
  ),
);
Input.displayName = "Input";

export const Select = forwardRef<HTMLSelectElement, SelectHTMLAttributes<HTMLSelectElement>>(
  ({ className, ...props }, ref) => <select data-ui="select" ref={ref} className={cn("min-h-11 w-full min-w-0 max-w-full rounded-control border border-field bg-surface px-3 py-2.5 text-sm font-normal text-text-primary disabled:cursor-not-allowed disabled:opacity-60", !props.multiple && (props.size ?? 1) <= 1 && "select-dropdown", className)} {...props} />,
);
Select.displayName = "Select";

export const Textarea = forwardRef<HTMLTextAreaElement, TextareaHTMLAttributes<HTMLTextAreaElement>>(
  ({ className, ...props }, ref) => <textarea data-ui="textarea" ref={ref} className={cn("min-h-28 w-full min-w-0 max-w-full resize-y rounded-control border border-field bg-surface px-3 py-2.5 text-sm font-normal text-text-primary placeholder:text-text-secondary disabled:opacity-60", className)} {...props} />,
);
Textarea.displayName = "Textarea";

export const Checkbox = forwardRef<HTMLInputElement, InputHTMLAttributes<HTMLInputElement>>(
  ({ className, ...props }, ref) => <input ref={ref} {...props} type="checkbox" className={cn("size-4 shrink-0 accent-primary disabled:cursor-not-allowed", className)} />,
);
Checkbox.displayName = "Checkbox";

export const Radio = forwardRef<HTMLInputElement, InputHTMLAttributes<HTMLInputElement>>(
  ({ className, ...props }, ref) => <input ref={ref} {...props} type="radio" className={cn("size-4 shrink-0 accent-primary disabled:cursor-not-allowed", className)} />,
);
Radio.displayName = "Radio";
