import { HOME_STRINGS } from "../components/home/home-strings";
import { withBase } from "./base";
import { type DocPage, getPages, sortPages } from "./content";
import { SITE_TITLE } from "./i18n";
import { mdxToMarkdown } from "./markdown/mdx-to-markdown";
import { TABS } from "./tabs";

// The site as plain text: /llms.txt lists the public pages, and each one is Markdown at <path>.md.

/** Public pages: no internal tab or page, and no Vietnamese page that only falls back to English. */
export async function publicPages(): Promise<DocPage[]> {
  const pages = (await getPages()).filter((p) => !p.tab.internal && !p.entry.data.internal && !p.fallback);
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

/** A page as Markdown: its title, its description, then its body. */
export function pageMarkdown(p: DocPage): string {
  const { title, description } = p.entry.data;
  return `# ${title}\n\n${description}\n\n${mdxToMarkdown(p.entry.body ?? "", p.lang)}`;
}
