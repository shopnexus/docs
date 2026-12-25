import type { GlossaryCategory } from "../../data/glossary";

interface GlossaryStrings {
  filter: string;
  all: string;
  category: string;
  term: string;
  meaning: string;
  count: string;
  seeAlso: string;
  none: string;
  categories: Record<GlossaryCategory, string>;
}

export const GLOSSARY_STRINGS: GlossaryStrings = {
  filter: "Filter terms…",
  all: "All",
  category: "Category",
  term: "Term",
  meaning: "What it means",
  count: "{n} terms",
  seeAlso: "See also",
  none: "No terms match. Try fewer letters.",
  categories: {
    marketplace: "Marketplace",
    architecture: "Architecture",
    api: "API & integration",
  },
};
