import { cn } from "./utils";

export function ThreadlineLogo({ inverse = false, mark = false, className }: { inverse?: boolean; mark?: boolean; className?: string }) {
  return <img src={mark ? "/logo/threadline-mark.svg" : inverse ? "/logo/threadline-logo-white.svg" : "/logo/threadline-logo.svg"} alt="Threadline" className={cn("block h-auto", className)} />;
}
