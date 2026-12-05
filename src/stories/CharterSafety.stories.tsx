import type { Meta, StoryObj } from "@storybook/react-vite";
import { EntrySafetyNotice } from "../app/EntrySafetyNotice";
const meta = { title: "Patterns/Entry safety", component: EntrySafetyNotice, tags: ["autodocs"] } satisfies Meta<typeof EntrySafetyNotice>;
export default meta;
type Story = StoryObj<typeof meta>;
export const AtPointOfEntry: Story = {};
