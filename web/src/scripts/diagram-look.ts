/** The look Mermaid cannot give by itself: compact questions, a colour for each node's part in the flow, a title and details in a node. */

/** Draws a flowchart's questions as hexagons: a diamond around a sentence takes four times its room. */
export function compactQuestions(source: string): string {
  if (!/^\s*(?:flowchart|graph)\b/.test(source)) return source;
  // Labels come first, so braces inside one stay as they are.
  return source.replace(
    /\b(\w+)\{(?!\{)\s*("[^"]*"|[^{}"]+?)\s*\}|"[^"]*"|\[[^\]"]*\]|\|[^|"]*\|/g,
    (all, id?: string, label?: string) => (id && label ? `${id}{{${label}}}` : all),
  );
}

/** An ending that refuses, fails or does nothing. */
const REFUSED =
  /^(?:[45]\d\d\b|refuse|reject|fail|cancel|expired?\b|drop|declined|lost\b|dismissed|timed_out|unsupported|unreachable|skipped|invalid_|session_revoked|not served|exits|try_again|login_locked|listing_state_conflict|pickup_not_configured|the call fails)/i;

/** Every link of a flow or a state diagram, as [from, to]; `[*]` is a state diagram's start and end. */
function stateLinks(source: string): [string, string][] {
  return [...source.matchAll(/^\s*(\S+)\s*-->\s*([^\s:]+)/gm)].map(([, from = "", to = ""]) => [from, to]);
}

function flowLinks(svg: SVGSVGElement, ids: Iterable<string>): [string, string][] {
  const known = new Set(ids);
  return [...svg.querySelectorAll<SVGPathElement>("path.flowchart-link")].flatMap((edge) => {
    const name = /L_(.+)_\d+$/.exec(edge.id)?.[1] ?? "";
    const from = [...known].find((id) => name.startsWith(`${id}_`) && known.has(name.slice(id.length + 1)));
    return from ? [[from, name.slice(from.length + 1)] as [string, string]] : [];
  });
}

/** Names each node's part, which diagram.css colours. */
function markParts(svg: SVGSVGElement, source: string) {
  const states = /^\s*stateDiagram/.test(source);
  const nodes = new Map<string, SVGGElement>();
  for (const node of svg.querySelectorAll<SVGGElement>("g.node")) {
    const id = /(?:flowchart|state)-(.+)-\d+$/.exec(node.id)?.[1];
    if (id && !/_(?:start|end)$/.test(id)) nodes.set(id, node);
  }
  const links = states ? stateLinks(source) : flowLinks(svg, nodes.keys());
  if (links.length === 0) return;
  const enters = new Set(links.filter(([from]) => from !== "[*]").map(([, to]) => to));
  const leaves = new Set(links.filter(([, to]) => to !== "[*]").map(([from]) => from));
  const first = states ? new Set(links.filter(([from]) => from === "[*]").map(([, to]) => to)) : undefined;
  for (const [id, node] of nodes) {
    const part = () => {
      if (source.includes(`${id}{{`)) return "is-question";
      if (source.includes(`${id}[(`)) return "is-store";
      if (REFUSED.test(node.textContent?.trim() ?? "") && (states || !leaves.has(id))) return "is-refused";
      if (!enters.has(id) && !leaves.has(id)) return "";
      if (first ? first.has(id) : !enters.has(id)) return "is-start";
      return leaves.has(id) ? "" : "is-end";
    };
    const name = part();
    if (name) node.classList.add(name);
  }
}

/** The lines after a node's first are its details, unless the first one runs on. */
function markDetails(svg: SVGSVGElement) {
  for (const p of svg.querySelectorAll("g.node:not(.is-question) .nodeLabel p")) {
    const br = p.querySelector("br");
    if (!br || /[,:(]\s*$/.test(br.previousSibling?.textContent ?? "")) continue;
    const details = document.createElement("span");
    details.className = "node-details";
    while (br.nextSibling) details.append(br.nextSibling);
    p.append(details);
  }
}

export function dress(svg: SVGSVGElement, source: string) {
  markParts(svg, source);
  markDetails(svg);
}
