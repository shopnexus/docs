/**
 * Renders ```mermaid figures (see src/lib/markdown/remark-mermaid.ts). Mermaid is loaded
 * only on pages that have a diagram, and every diagram is drawn again when the theme flips,
 * because Mermaid bakes its colours into the SVG.
 */
import { compactQuestions, dress } from "./diagram-look";

type Mermaid = typeof import("mermaid").default;

// The prebuilt bundle carries its own copy of langium's dependencies. The package entry
// would resolve them from node_modules, where @astrojs/check hoists an incompatible
// vscode-jsonrpc.
const load = () =>
  // @ts-expect-error the bundle ships no type declarations; the type comes from the package entry
  import("mermaid/dist/mermaid.esm.min.mjs").then((m: { default: Mermaid }) => m.default);

let mermaid: Promise<Mermaid> | undefined;
let run = 0;

function token(style: CSSStyleDeclaration, name: string): string {
  return style.getPropertyValue(name).trim();
}

function themeVariables() {
  const s = getComputedStyle(document.documentElement);
  const node = token(s, "--diagram-node");
  const line = token(s, "--diagram-line");
  const text = token(s, "--diagram-text");
  const edge = token(s, "--diagram-edge");
  const store = token(s, "--diagram-store");
  return {
    fontFamily: '"Inter Variable", ui-sans-serif, system-ui, sans-serif',
    fontSize: "14px",
    background: "transparent",
    primaryColor: node,
    primaryBorderColor: line,
    primaryTextColor: text,
    secondaryColor: store,
    secondaryBorderColor: line,
    secondaryTextColor: text,
    tertiaryColor: node,
    tertiaryBorderColor: line,
    tertiaryTextColor: text,
    lineColor: edge,
    textColor: text,
    mainBkg: node,
    nodeBorder: line,
    clusterBkg: store,
    clusterBorder: line,
    edgeLabelBackground: token(s, "--bg-page"),
    actorBkg: node,
    actorBorder: line,
    actorTextColor: text,
    actorLineColor: edge,
    signalColor: text,
    signalTextColor: text,
    labelBoxBkgColor: node,
    labelBoxBorderColor: line,
    labelTextColor: text,
    loopTextColor: text,
    noteBkgColor: store,
    noteBorderColor: line,
    noteTextColor: text,
    activationBkgColor: store,
    activationBorderColor: line,
    sequenceNumberColor: token(s, "--on-brand"),
  };
}

/** A diagram drawn smaller than this has text too small to read. */
const READABLE = 0.8;
/** The smallest scale; a wider diagram scrolls inside its figure. */
const FLOOR = 0.7;
/** The tallest a sideways flow may become when turned, in px. */
const TALLEST = 1300;

function sizeOf(svg: string): { width: number; height: number } {
  const [, , width = 1, height = 1] = (/viewBox="([^"]+)"/.exec(svg)?.[1] ?? "").split(/\s+/).map(Number);
  return { width, height };
}

const withConfig = (config: object, source: string) => `%%{init: ${JSON.stringify(config)}}%%\n${source}`;

/**
 * The same diagram in forms that may suit a narrower column, best first: a sequence with
 * its labels wrapped to its lanes, a flow turned the other way or packed tighter.
 */
function narrower(source: string, width: number): string[] {
  if (/^\s*sequenceDiagram/.test(source)) {
    const actors = source.match(/^\s*(?:participant|actor)\s/gm)?.length ?? 4;
    const gap = 16;
    const lane = Math.round(Math.max(110, Math.min(200, (width - 32) / actors - gap)));
    const sequence = { wrap: true, width: lane, actorMargin: gap, diagramMarginX: 16, messageMargin: 26 };
    return [withConfig({ sequence }, source)];
  }
  const turned = source
    .replace(/^(\s*(?:flowchart|graph)\s+)(LR|TD|TB)\b/, (_, head, way) => head + (way === "LR" ? "TD" : "LR"))
    .replace(/^(\s*direction\s+)LR\b/m, "$1TB");
  if (turned === source) return [];
  const flowchart = { wrappingWidth: 120, nodeSpacing: 16, padding: 8 };
  return [turned, withConfig({ flowchart }, source), withConfig({ flowchart }, turned)];
}

/** Draws source to fit width: as written when that is readable, else in the first form that is, else in the widest-scaled one. */
async function draw(m: Mermaid, id: string, source: string, width: number): Promise<string> {
  let best = (await m.render(id, source)).svg;
  let scale = width / sizeOf(best).width;
  if (scale >= READABLE) return best;
  for (const [i, form] of narrower(source, width).entries()) {
    const { svg } = await m.render(`${id}-${i}`, form);
    const size = sizeOf(svg);
    const next = width / size.width;
    if (next <= scale || size.height * Math.min(1, next) > TALLEST) continue;
    best = svg;
    scale = next;
    if (scale >= READABLE) break;
  }
  return best;
}

async function renderAll() {
  const figures = [...document.querySelectorAll<HTMLElement>("[data-diagram]")];
  if (figures.length === 0) return;
  mermaid ??= load();
  const m = await mermaid;
  const pass = ++run;
  m.initialize({
    startOnLoad: false,
    theme: "base",
    themeVariables: themeVariables(),
    securityLevel: "strict",
    fontSize: 14,
    // Changes a label's width, so Mermaid must know it while it lays out.
    themeCSS: ".nodeLabel { font-weight: 550; }",
    flowchart: { curve: "basis", padding: 16, nodeSpacing: 32, rankSpacing: 40, htmlLabels: true },
    sequence: {
      actorMargin: 56,
      boxMargin: 8,
      mirrorActors: false,
      showSequenceNumbers: true,
    },
  });
  for (const [i, figure] of figures.entries()) {
    const source = compactQuestions(figure.querySelector<HTMLElement>("[data-diagram-src]")?.textContent ?? "");
    try {
      const style = getComputedStyle(figure);
      const width = figure.clientWidth - Number.parseFloat(style.paddingLeft) - Number.parseFloat(style.paddingRight);
      const svg = await draw(m, `diagram-${pass}-${i}`, source, width);
      if (pass !== run) return;
      let canvas = figure.querySelector<HTMLElement>(".diagram-canvas");
      if (!canvas) {
        canvas = document.createElement("div");
        canvas.className = "diagram-canvas";
        figure.prepend(canvas);
      }
      canvas.innerHTML = svg;
      const drawn = canvas.querySelector("svg");
      if (drawn) dress(drawn, source);
      canvas.style.setProperty("--least", `${Math.round(sizeOf(svg).width * FLOOR)}px`);
      figure.dataset.rendered = "";
    } catch (error) {
      console.error("diagram failed to render", error);
    }
  }
}

new MutationObserver(() => void renderAll()).observe(document.documentElement, {
  attributes: true,
  attributeFilter: ["data-theme"],
});

export function initDiagrams() {
  void renderAll();
}
