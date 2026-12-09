import type { APIRoute, GetStaticPaths } from "astro";
import type { DocPage } from "../../lib/content";
import { pageMarkdown, publicPages } from "../../lib/plain-pages";

export const getStaticPaths = (async () => {
  const pages = await publicPages();
  return pages.map((page) => ({
    params: { lang: page.lang, slug: page.url.split("/").slice(2).join("/") },
    props: { page },
  }));
}) satisfies GetStaticPaths;

export const GET: APIRoute<{ page: DocPage }> = async ({ props }) =>
  new Response(await pageMarkdown(props.page), { headers: { "Content-Type": "text/markdown; charset=utf-8" } });
