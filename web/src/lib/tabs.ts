import { DOCS_INTERNAL } from "astro:env/server";

export type TabId =
  | "get-started"
  | "marketplace"
  | "requirements"
  | "architecture"
  | "agent"
  | "api"
  | "operations"
  | "developers";

export interface Tab {
  id: TabId;
  /** Section illustration under public/img/. */
  img: string;
  /** Remix icon used where an illustration is too large (search scopes). */
  icon: string;
  internal: boolean;
  label: string;
  blurb: string;
}

/** Internal tabs and internal pages exist only in a `DOCS_INTERNAL=true` build. */
export const INTERNAL_BUILD = DOCS_INTERNAL;

const ALL_TABS: Tab[] = [
  {
    id: "get-started",
    img: "/img/sec-start.webp",
    icon: "ri:flag-line",
    internal: false,
    label: "Get started",
    blurb: "What ShopNexus is, how to run it and the words the docs use.",
  },
  {
    id: "marketplace",
    img: "/img/sec-guides.webp",
    icon: "ri:store-2-line",
    internal: false,
    label: "Marketplace",
    blurb: "How buying and selling work: listings, COD with inspection, trust.",
  },
  {
    id: "requirements",
    img: "/img/sec-guides.webp",
    icon: "ri:list-check-3",
    internal: false,
    label: "Requirements",
    blurb: "Use cases, rules and quality requirements, with the code and tests behind each.",
  },
  {
    id: "architecture",
    img: "/img/sec-reference.webp",
    icon: "ri:node-tree",
    internal: false,
    label: "Architecture",
    blurb: "The backend's modules, durable flows and the features built on them.",
  },
  {
    id: "agent",
    img: "/img/sec-agent.webp",
    icon: "ri:robot-2-line",
    internal: false,
    label: "AI agent",
    blurb: "The console's assistant: what it reads, how a run goes and where it stops.",
  },
  {
    id: "api",
    img: "/img/sec-developers.webp",
    icon: "ri:braces-line",
    internal: false,
    label: "API",
    blurb: "How clients talk to the server: sign-in, errors, paging, live updates.",
  },
  {
    id: "operations",
    img: "/img/docs-troubleshoot.webp",
    icon: "ri:rocket-2-line",
    internal: false,
    label: "Operations",
    blurb: "Running, deploying and watching the system.",
  },
  {
    id: "developers",
    img: "/img/sec-developers.webp",
    icon: "ri:code-s-slash-line",
    internal: true,
    label: "Developers",
    blurb: "Write and publish pages on this site.",
  },
];

export const TABS: Tab[] = ALL_TABS.filter((tab) => INTERNAL_BUILD || !tab.internal);

export function findTab(id: string): Tab | undefined {
  return TABS.find((tab) => tab.id === id);
}
