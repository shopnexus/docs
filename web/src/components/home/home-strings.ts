import { SITE_NAME } from "../../lib/site";

interface PathCard {
  /** Page the card opens (path without the language prefix). */
  href: string;
  /** Illustration on the card. */
  img: string;
  title: string;
  body: string;
  cta: string;
  /** Only shown in an internal build (links into an internal tab). */
  internal?: boolean;
}

interface HomeStrings {
  badge: string;
  title: string;
  lead: string;
  popularLabel: string;
  startTitle: string;
  startLead: string;
  paths: PathCard[];
  popularTitle: string;
  popularLead: string;
  browseTitle: string;
  browseLead: (n: number) => string;
  recentTitle: string;
  recentLead: string;
  updatedBadge: string;
  stuckTitle: string;
  stuckBody: string;
  stuckCta: string;
  footerGlossary: string;
  footerTroubleshooting: string;
  footerAdmin: string;
}

/** Curated starting points; entries whose page does not exist are skipped at build time. */
export const POPULAR = [
  { href: "/marketplace", icon: "ri:store-2-line" },
  { href: "/marketplace/cod-deal", icon: "ri:truck-line" },
  { href: "/marketplace/trust-and-sanctions", icon: "ri:shield-check-line" },
  { href: "/architecture", icon: "ri:node-tree" },
  { href: "/architecture/durable-flows", icon: "ri:loop-left-line" },
  { href: "/api", icon: "ri:braces-line" },
];

export const QUICK_CHIPS = ["/marketplace/cod-deal", "/architecture", "/get-started/quick-start"];

export const HOME_STRINGS: HomeStrings = {
  badge: `${SITE_NAME} developer docs`,
  title: `How ${SITE_NAME} works, from listing to doorstep.`,
  lead: "A marketplace where people buy and sell to each other, and buyers check the item at the door before they pay. How it works, and how it is built.",
  popularLabel: "Popular:",
  startTitle: "Start here",
  startLead: "Pick the path that matches what you came to do.",
  paths: [
    {
      href: "/get-started/quick-start",
      img: "/img/sec-start.webp",
      title: "I'm new here",
      body: "Run the docs and the platform on your machine.",
      cta: "Quick start",
    },
    {
      href: "/marketplace",
      img: "/img/sec-guides.webp",
      title: "I want the big picture",
      body: "Listings, COD with inspection and how trust replaces a judge.",
      cta: "Read the model",
    },
    {
      href: "/architecture",
      img: "/img/sec-reference.webp",
      title: "I work on the backend",
      body: "Modules, durable flows and the features built on them.",
      cta: "Read the architecture",
    },
    {
      href: "/api",
      img: "/img/sec-developers.webp",
      title: "I build a client",
      body: "Sign-in, errors, paging and live updates.",
      cta: "Open the API",
    },
  ],
  popularTitle: "Good places to start",
  popularLead: "Pages that make the rest of the docs easier to read.",
  browseTitle: "Browse the docs",
  browseLead: (n) => `${n} sections, from the marketplace rules down to deployment.`,
  recentTitle: "Recently updated",
  recentLead: "Pages changed most recently, newest first.",
  updatedBadge: "Updated",
  stuckTitle: "Stuck on something?",
  stuckBody: "Common problems when running the stack or calling the API.",
  stuckCta: "Open troubleshooting",
  footerGlossary: "Glossary",
  footerTroubleshooting: "Troubleshooting",
  footerAdmin: "Contact your administrator",
};
