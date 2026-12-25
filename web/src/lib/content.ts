import { type CollectionEntry, getCollection } from "astro:content";
import { INTERNAL_BUILD, TABS, type Tab } from "./tabs";

export type DocEntry = CollectionEntry<"docs">;

/** One routed docs page. */
export interface DocPage {
  tab: Tab;
  /** Path inside the tab: "" for the tab landing, "settings/memory" for nested pages. */
  slug: string;
  url: string;
  entry: DocEntry;
}

export interface NavGroup {
  label: string;
  order: number;
  pages: DocPage[];
}

let cache: DocPage[] | undefined;

/** Every page of this build, internal pages only in an internal build. */
export async function getPages(): Promise<DocPage[]> {
  if (cache) return cache;
  const entries = await getCollection("docs", (e) => INTERNAL_BUILD || !e.data.internal);
  cache = entries.flatMap((entry) => {
    const [tabId, ...slug] = pathKey(`/${entry.id}`).slice(1).split("/");
    const tab = TABS.find((t) => t.id === tabId);
    return tab ? [{ tab, slug: slug.join("/"), url: `/${entry.id}`, entry }] : [];
  });
  return cache;
}

export function sortPages(a: DocPage, b: DocPage): number {
  const x = a.entry.data;
  const y = b.entry.data;
  return x.groupOrder - y.groupOrder || x.order - y.order || x.title.localeCompare(y.title);
}

/** Left-nav groups for one tab, in frontmatter order. */
export function navFor(pages: DocPage[], tabId: string): NavGroup[] {
  const groups = new Map<string, NavGroup>();
  for (const page of pages.filter((p) => p.tab.id === tabId).sort(sortPages)) {
    const { group, groupOrder } = page.entry.data;
    const existing = groups.get(group) ?? { label: group, order: groupOrder, pages: [] };
    existing.pages.push(page);
    groups.set(group, existing);
  }
  return [...groups.values()].sort((a, b) => a.order - b.order);
}

/** A page's path without the /en prefix. */
export function pathKey(url: string): string {
  return url.replace(/^\/en(?=\/|$)/, "").replace(/\/$/, "");
}
