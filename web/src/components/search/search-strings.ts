/** Chrome strings for the ⌘K modal (docs DS §5, §9). Passed to the client script as JSON. */
export const SEARCH_STRINGS = {
  placeholder: "Search docs…",
  all: "All",
  clear: "Clear",
  recent: "Recent",
  suggested: "Suggested for this page",
  quick: "Quick actions",
  toggleTheme: "Switch to dark theme",
  toggleThemeLight: "Switch to light theme",
  copyLink: "Copy link to this page",
  linkCopied: "Link copied",
  navigate: "Navigate",
  open: "Open",
  scope: "Switch scope",
  close: "Close",
  results: "{n} results",
  noResultsTitle: "No results for “{q}”",
  noResultsBody: "We searched every section. Try the words you see on screen, or fewer words.",
  tryLabel: "Try:",
  tries: ["quick start", "glossary"],
  browseGlossary: "Browse glossary",
  troubleshooting: "Troubleshooting",
  loading: "Searching…",
  unavailable: "The search index is created by `bun run build`. Run a build, then `bun run preview`.",
};

export type SearchStrings = typeof SEARCH_STRINGS;
