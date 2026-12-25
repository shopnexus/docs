/** Product name shown in the top bar, page titles and footer. */
export const SITE_NAME = "ShopNexus";
export const SITE_TITLE = `${SITE_NAME} Docs`;

export const STRINGS = {
  docs: "Docs",
  search: "Search docs…",
  searchHero: "Search listings, deals, modules and terms…",
  onThisPage: "On this page",
  related: "Related",
  helpful: "Was this page helpful?",
  yes: "Yes",
  no: "No",
  thanks: "Thanks — your answer is saved in this browser.",
  prev: "Previous",
  next: "Next",
  minRead: (n: number | string) => `${n} min read`,
  updated: (d: string) => `Updated ${d}`,
  copyPage: "Copy page",
  copied: "Copied",
  menu: "Menu",
  close: "Close",
  theme: "Theme",
  themeNames: { system: "System", light: "Light", dark: "Dark" },
  skip: "Skip to content",
  zoom: "Zoom",
  tapZoom: "Tap to zoom",
  fit: "Fit",
  actualSize: "Actual size",
  openGlossary: "Open in glossary",
  stepsProgress: (done: number | string, total: number | string) => `${done} of ${total} steps`,
  markDone: "Mark step as done",
  beforeStart: "Before you start",
  time: "Time",
  who: "Who can do this",
  keyRules: "Key rules",
  internalRibbon: "Internal — not published",
  footerCopy: `© 2026 ${SITE_NAME}.`,
  glossary: "Glossary",
  troubleshooting: "Troubleshooting",
};

export const AUDIENCE_LABEL: Record<string, string> = {
  everyone: "Everyone",
  users: "Users",
  admins: "Admins",
  developers: "Developers",
};

export const AUDIENCE_ICON: Record<string, string> = {
  everyone: "ri:user-line",
  users: "ri:user-line",
  admins: "ri:shield-user-line",
  developers: "ri:code-s-slash-line",
};

export const TYPE_LABEL: Record<string, string> = {
  tutorial: "Tutorial",
  "how-to": "How-to",
  concept: "Concept",
  reference: "Reference",
  overview: "Overview",
};

export const TYPE_ICON: Record<string, string> = {
  tutorial: "ri:graduation-cap-line",
  "how-to": "ri:guide-line",
  concept: "ri:lightbulb-line",
  reference: "ri:book-2-line",
  overview: "ri:compass-3-line",
};

const MONTHS_EN = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];

/** "12 Oct 2026" (docs DS §9); `short` drops the year. */
export function formatDate(date: Date, short = false): string {
  const d = date.getUTCDate();
  const m = date.getUTCMonth();
  const y = date.getUTCFullYear();
  return short ? `${d} ${MONTHS_EN[m]}` : `${d} ${MONTHS_EN[m]} ${y}`;
}
