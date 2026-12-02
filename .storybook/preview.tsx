import type { Preview } from "@storybook/react-vite";
import { StoryDemoProvider } from "./demo";
import "../src/styles.css";

const preview: Preview = {
  parameters: {
    layout: "padded",
    controls: { expanded: true },
    options: { storySort: { order: ["Foundations", "Components", "Patterns", "Pages"] } },
    backgrounds: { options: { workspace: { name: "Workspace", value: "#f5f7f6" }, surface: { name: "Surface", value: "#ffffff" } } },
    a11y: { test: "todo" },
    docs: { toc: true },
  },
  initialGlobals: { backgrounds: { value: "workspace" } },
  decorators: [(Story, context) => <StoryDemoProvider key={context.id} role={context.parameters.role ?? "clinician"} empty={context.parameters.empty ?? false} familyActivity={context.parameters.familyActivity ?? false} sharingActivity={context.parameters.sharingActivity ?? false}><Story /></StoryDemoProvider>],
};

export default preview;
