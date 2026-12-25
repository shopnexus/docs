import type { BlockContent, ListItem, Paragraph, PhrasingContent, Root, RootContent } from "mdast";
import remarkGfm from "remark-gfm";
import remarkMdx from "remark-mdx";
import remarkParse from "remark-parse";
import remarkStringify from "remark-stringify";
import { unified } from "unified";
import { glossary } from "../../data/glossary";
import { links as systemLinks } from "../../data/system-map";
import { withBase } from "../base";
import { schemaMarkdown } from "../schema";
import { STRINGS } from "../site";

// Turns a page's MDX into plain Markdown a reader or a model can grep: components become
// text, lists and quotes, and site links gain the base.

const mdxParser = unified().use(remarkParse).use(remarkMdx).use(remarkGfm);
const mdParser = unified().use(remarkParse).use(remarkGfm);
const printer = unified().use(remarkGfm).use(remarkStringify, { bullet: "-", emphasis: "_", fences: true, rule: "-" });

type Node = RootContent;
type Value = string | number | boolean | null | undefined | Value[] | { [key: string]: Value };

interface Estree {
  type: string;
  value?: Value;
  name?: string;
  elements?: (Estree | null)[];
  properties?: { key: Estree; value: Estree }[];
  quasis?: { value: { cooked?: string } }[];
  expressions?: unknown[];
  body?: { expression?: Estree }[];
}

interface JsxAttr {
  type: string;
  name?: string;
  value?: string | null | { data?: { estree?: Estree } };
}

interface JsxNode {
  name: string | null;
  attributes: JsxAttr[];
  children: Node[];
}

/** The value of a literal expression attribute, such as an array of objects. */
function literal(e: Estree | null | undefined): Value {
  switch (e?.type) {
    case "Literal":
      return e.value;
    case "TemplateLiteral":
      return e.expressions?.length ? undefined : e.quasis?.[0]?.value.cooked;
    case "ArrayExpression":
      return (e.elements ?? []).map(literal);
    case "ObjectExpression":
      return Object.fromEntries((e.properties ?? []).map((p) => [String(p.key.name ?? p.key.value), literal(p.value)]));
    default:
      return undefined;
  }
}

function attrs(node: JsxNode): Record<string, Value> {
  const out: Record<string, Value> = {};
  for (const a of node.attributes) {
    if (a.type !== "mdxJsxAttribute" || !a.name) continue;
    if (a.value === null || a.value === undefined) out[a.name] = true;
    else if (typeof a.value === "string") out[a.name] = a.value;
    else out[a.name] = literal(a.value.data?.estree?.body?.[0]?.expression);
  }
  return out;
}

const str = (v: Value): string => (typeof v === "string" || typeof v === "number" ? String(v) : "");
const list = (v: Value): Value[] => (Array.isArray(v) ? v : []);
const text = (value: string): PhrasingContent => ({ type: "text", value });
const strong = (value: string): PhrasingContent => ({ type: "strong", children: [text(value)] });
const para = (...children: PhrasingContent[]): Paragraph => ({ type: "paragraph", children });

/** Markdown written here, such as a sequence's steps, parsed into nodes. */
function md(source: string): Node[] {
  return links((mdParser.parse(source) as Root).children);
}

function item(children: Node[]): ListItem {
  return { type: "listItem", spread: false, children: children as BlockContent[] };
}

/** A paragraph's phrasing, or the nodes as they are. */
function phrasing(nodes: Node[]): PhrasingContent[] {
  return nodes.flatMap((n) => (n.type === "paragraph" ? n.children : [n as PhrasingContent]));
}

/** The children of a named component, each named child converted. */
function named(nodes: Node[], name: string): JsxNode[] {
  return nodes.filter((n) => isJsx(n) && (n as unknown as JsxNode).name === name) as unknown as JsxNode[];
}

function isJsx(n: Node): boolean {
  return n.type === "mdxJsxFlowElement" || n.type === "mdxJsxTextElement";
}

function component(node: JsxNode): Node[] {
  const a = attrs(node);
  const kids = () => convert(node.children);
  const t = STRINGS;
  switch (node.name) {
    case "Req":
      return [text(str(a.id))];
    case "Kbd":
      return [
        {
          type: "inlineCode",
          value: phrasing(kids())
            .map((n) => ("value" in n ? n.value : ""))
            .join(""),
        },
      ];
    case "UI":
      return [{ type: "strong", children: phrasing(kids()) }];
    case "Callout":
      return [
        {
          type: "blockquote",
          children: [...(a.title ? [para(strong(`${str(a.title)}.`))] : []), ...kids()] as BlockContent[],
        },
      ];
    case "Step":
    case "Accordion":
      return [para(strong(str(a.title))), ...kids()];
    case "KeyRules":
      return [para(strong(str(a.title) || t.keyRules)), ...kids()];
    case "Steps":
      return [
        {
          type: "list",
          ordered: true,
          spread: false,
          children: named(node.children, "Step").map((s) => item(component(s))),
        },
      ];
    case "Cards":
      return [{ type: "list", spread: false, children: named(node.children, "Card").map((c) => item(component(c))) }];
    case "Card": {
      const [first, ...rest] = kids();
      const lead: PhrasingContent = a.href
        ? { type: "link", url: withBase(str(a.href)), children: [text(str(a.title))] }
        : strong(str(a.title));
      const inline = first?.type === "paragraph" ? [text(": "), ...first.children] : [];
      return [para(lead, ...inline), ...(first && first.type !== "paragraph" ? [first] : []), ...rest];
    }
    case "Tabs": {
      const labels = list(a.labels).map(str);
      return named(node.children, "Tab").flatMap((tab, i) => [para(strong(labels[i] ?? "")), ...convert(tab.children)]);
    }
    case "Prereqs":
      return [
        para(strong(t.beforeStart)),
        ...md(
          [a.time && `- ${t.time}: ${str(a.time)}`, a.who && `- ${t.who}: ${str(a.who)}`].filter(Boolean).join("\n"),
        ),
        ...kids(),
      ];
    case "Sequence": {
      const actors = new Map(
        list(a.actors).map((x) => [str((x as Record<string, Value>).id), str((x as Record<string, Value>).label)]),
      );
      const steps = list(a.steps).map((x, i) => {
        const s = x as Record<string, Value>;
        const detail = s.detail ? ` (${str(s.detail)})` : "";
        return `${i + 1}. ${actors.get(str(s.from)) ?? str(s.from)} → ${actors.get(str(s.to)) ?? str(s.to)}: ${str(s.label)}${detail}`;
      });
      return md([a.caption ? `**${str(a.caption)}**` : "", steps.join("\n")].filter(Boolean).join("\n\n"));
    }
    case "Flow":
    case "Timeline": {
      const lines = list(a.steps ?? a.points).map((x, i) => {
        const s = x as Record<string, Value>;
        return `${i + 1}. ${s.at ? `${str(s.at)}: ` : ""}**${str(s.title)}**${s.detail ? `: ${str(s.detail)}` : ""}`;
      });
      return md([a.caption ? `**${str(a.caption)}**` : "", lines.join("\n")].filter(Boolean).join("\n\n"));
    }
    case "SystemMap":
      return md(`**The whole system**\n\n${systemLinks.map((l) => `- ${l.says}`).join("\n")}`);
    case "Statuses":
      return md(
        list(a.items)
          .map((x) => `- **${str((x as Record<string, Value>).name)}**: ${str((x as Record<string, Value>).desc)}`)
          .join("\n"),
      );
    case "DoDont": {
      const side = (title: Value, items: Value) =>
        `**${str(title)}**\n\n${list(items)
          .map((x) => `- ${str(x)}`)
          .join("\n")}`;
      return md(`${side(a.doTitle, a.do)}\n\n${side(a.dontTitle, a.dont)}`);
    }
    case "Shot":
      return md(`![${str(a.alt)}](${withBase(str(a.src))})${a.caption ? `\n\n_${str(a.caption)}_` : ""}`);
    case "Glossary":
      return md(glossary.map((g) => `- **${g.term}**: ${g.definition}`).join("\n"));
    case "SchemaExplorer":
      return md(schemaMarkdown());
    // Generated or interactive parts have no text of their own.
    case "ReqTable":
    case "UseCases":
    case "ApiPlayground":
    case "RunPreview":
      return [];
    default:
      return kids();
  }
}

/** Site-relative links and images gain the base. */
function links(nodes: Node[]): Node[] {
  for (const n of nodes) {
    if ((n.type === "link" || n.type === "image" || n.type === "definition") && n.url.startsWith("/"))
      n.url = withBase(n.url);
    if ("children" in n) links(n.children as Node[]);
  }
  return nodes;
}

function convert(nodes: Node[]): Node[] {
  return nodes.flatMap((n): Node[] => {
    switch (n.type) {
      case "mdxjsEsm":
      case "mdxFlowExpression":
      case "mdxTextExpression":
        return [];
      case "mdxJsxFlowElement":
      case "mdxJsxTextElement":
        return component(n as unknown as JsxNode);
      case "link":
      case "image":
      case "definition":
        return links([n]);
      default:
        if ("children" in n) (n as { children: Node[] }).children = convert(n.children as Node[]);
        return [n];
    }
  });
}

/** Links that hidden says lead nowhere public become their text. */
function unlink(nodes: Node[], hidden: (url: string) => boolean): Node[] {
  return nodes.flatMap((n): Node[] => {
    if (n.type === "link" && hidden(n.url)) return unlink(n.children as Node[], hidden);
    if (n.type === "definition" && hidden(n.url)) return [];
    if ("children" in n) (n as { children: Node[] }).children = unlink(n.children as Node[], hidden);
    return [n];
  });
}

/** A page's MDX body as Markdown, for the page's language; hidden names links to drop, keeping their text. */
export function mdxToMarkdown(body: string, hidden: (url: string) => boolean = () => false): string {
  const tree = mdxParser.parse(body) as Root;
  tree.children = unlink(convert(tree.children), hidden);
  return printer.stringify(tree);
}
