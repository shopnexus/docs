import { getCollection } from "astro:content";
import { HOME_STRINGS } from "../components/home/home-strings";
import { stripBase, withBase } from "./base";
import { type DocPage, getPages, sortPages } from "./content";
import { LANGS, SITE_TITLE } from "./i18n";
import { mdxToMarkdown } from "./markdown/mdx-to-markdown";
import { TABS } from "./tabs";

// The site as plain text: /llms.txt lists the public pages, and each one is Markdown at <path>.md.

let internal: Promise<Set<string>> | undefined;

/** Keys ("agent/setup") of pages that are internal in any language, or sit in an internal tab, whatever the build. */
function internalKeys(): Promise<Set<string>> {
  internal ??= getCollection("docs").then((entries) => {
    const keys = new Set<string>();
    for (const e of entries) {
      const key = e.id.split("/").slice(1).join("/");
      if (e.data.internal || TABS.find((t) => t.id === key.split("/")[0])?.internal) keys.add(key);
    }
    return keys;
  });
  return internal;
}

/** The key of a site route such as /vi/agent/setup/#x, or undefined for another link. */
function routeKey(url: string): string | undefined {
  const path = stripBase(url.split(/[?#]/)[0] ?? "").replace(/\/+$/, "");
  const [, lang, ...rest] = path.split("/");
  return LANGS.some((l) => l === lang) ? rest.join("/").replace(/^index$/, "") : undefined;
}

/** Whether a link leads to an internal page, which the plain copy does not link. */
export async function hiddenLink(): Promise<(url: string) => boolean> {
  const keys = await internalKeys();
  return (url) => {
    const key = url.startsWith("/") ? routeKey(url) : undefined;
    return key !== undefined && [...keys].some((k) => k === key || k.replace(/\/index$/, "") === key);
  };
}

/** Public pages: none whose page is internal in any language or whose tab is, and no Vietnamese page that only falls back to English. */
export async function publicPages(): Promise<DocPage[]> {
  const keys = await internalKeys();
  const pages = (await getPages()).filter(
    (p) => !p.tab.internal && !p.entry.data.internal && !p.fallback && !keys.has(p.url.split("/").slice(2).join("/")),
  );
  const tab = (p: DocPage) => TABS.indexOf(p.tab);
  return pages.sort((a, b) => tab(a) - tab(b) || sortPages(a, b));
}

function entry(p: DocPage): string {
  const { title, description } = p.entry.data;
  const line = `- [${title}](${withBase(`${p.url}/`)})`;
  return description ? `${line}: ${description}` : line;
}

/** The llms.txt index: English pages by tab, then the Vietnamese pages. */
export async function llmsText(): Promise<string> {
  const pages = await publicPages();
  const out = [`# ${SITE_TITLE}`, "", `> ${HOME_STRINGS.en.lead}`];
  for (const tab of TABS) {
    const en = pages.filter((p) => p.lang === "en" && p.tab === tab);
    if (en.length) out.push("", `## ${tab.label.en}`, "", ...en.map(entry));
  }
  const vi = pages.filter((p) => p.lang === "vi");
  if (vi.length) out.push("", "## Vietnamese", "", ...vi.map(entry));
  return `${out.join("\n")}\n`;
}

/** A page as Markdown: its title, its description, then its body, with no link to an internal page. */
export async function pageMarkdown(p: DocPage): Promise<string> {
  const { title, description } = p.entry.data;
  return `# ${title}\n\n${description}\n\n${mdxToMarkdown(p.entry.body ?? "", p.lang, await hiddenLink())}`;
}
