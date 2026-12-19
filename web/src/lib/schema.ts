import ELK, { type ElkExtendedEdge, type ElkNode } from "elkjs/lib/elk.bundled.js";
import raw from "../data/schema.json";

// The database schema written by docs/scripts/schema (`make schema` in the umbrella),
// laid out per Postgres schema at build time so the page needs no layout code.

export interface Column {
  name: string;
  type: string;
  nullable: boolean;
  default: string | null;
  pk: boolean;
  unique: boolean;
  comment: string | null;
}
export interface ForeignKey {
  name: string;
  columns: string[];
  ref: string;
  refColumns: string[];
  onDelete: string;
}
export interface Table {
  name: string;
  comment: string | null;
  partitioned: boolean;
  columns: Column[];
  foreignKeys: ForeignKey[];
  constraints: { name: string; def: string }[];
  indexes: { name: string; def: string }[];
}
export interface View {
  name: string;
  comment: string | null;
  columns: Column[];
  reads: string[];
}
export interface Schema {
  name: string;
  comment: string | null;
  tables: Table[];
  views: View[];
}

export const schemas = (raw as { schemas: Schema[] }).schemas;

// Card geometry, in CSS pixels. Widths are estimated from character counts in the mono font.
export const HEAD = 40;
export const ROW = 26;
const NAME_CH = 7.3;
const TYPE_CH = 6.8;
const MIN_W = 210;
const MAX_W = 380;

/** Postgres's long type names in the short form psql and most tools show. */
export function shortType(t: string): string {
  return t
    .replace("timestamp with time zone", "timestamptz")
    .replace("timestamp without time zone", "timestamp")
    .replace("time with time zone", "timetz")
    .replace("character varying", "varchar")
    .replace("double precision", "float8")
    .replace(/^bigint/, "int8")
    .replace(/^integer/, "int4")
    .replace(/^smallint/, "int2")
    .replace(/^real/, "float4")
    .replace(/^boolean/, "bool");
}

const widthOf = (title: string, cols: Column[]) =>
  Math.round(
    Math.min(
      MAX_W,
      Math.max(
        MIN_W,
        title.length * 7.6 + 64,
        ...cols.map((c) => 44 + c.name.length * NAME_CH + 20 + (shortType(c.type).length + 1) * TYPE_CH + 14),
      ),
    ),
  );

export interface Card {
  id: string;
  kind: "table" | "view" | "ref";
  schema: string;
  name: string;
  x: number;
  y: number;
  w: number;
  h: number;
  table?: Table;
  view?: View;
  /** For a card of another schema's table: that table's ID. */
  ref?: string;
}
export interface Edge {
  id: string;
  d: string;
  from: string;
  to: string;
  /** The child's column, for a foreign key. */
  column?: string;
  kind: "fk" | "self" | "reads" | "ref";
}
export interface Layout {
  schema: Schema;
  cards: Card[];
  edges: Edge[];
  width: number;
  height: number;
  /** Tables of other schemas whose foreign keys point here: table → referrers. */
  referencedBy: Map<string, string[]>;
}

const elk = new ELK();

/** An orthogonal polyline with rounded corners. */
type Point = { x: number; y: number };
function roundedPath(pts: Point[], r = 8): string {
  if (pts.length < 2) return "";
  const at = (i: number) => pts[i] as Point;
  let d = `M${at(0).x},${at(0).y}`;
  for (let i = 1; i < pts.length - 1; i++) {
    const [a, b, c] = [at(i - 1), at(i), at(i + 1)];
    const l1 = Math.hypot(b.x - a.x, b.y - a.y);
    const l2 = Math.hypot(c.x - b.x, c.y - b.y);
    const k = Math.min(r, l1 / 2, l2 / 2);
    const p1 = { x: b.x - ((b.x - a.x) / (l1 || 1)) * k, y: b.y - ((b.y - a.y) / (l1 || 1)) * k };
    const p2 = { x: b.x + ((c.x - b.x) / (l2 || 1)) * k, y: b.y + ((c.y - b.y) / (l2 || 1)) * k };
    d += ` L${p1.x.toFixed(1)},${p1.y.toFixed(1)} Q${b.x},${b.y} ${p2.x.toFixed(1)},${p2.y.toFixed(1)}`;
  }
  const z = at(pts.length - 1);
  return `${d} L${z.x},${z.y}`;
}

const rowY = (i: number) => HEAD + i * ROW + ROW / 2;

async function layoutSchema(s: Schema): Promise<Layout> {
  const children: ElkNode[] = [];
  const edges: ElkExtendedEdge[] = [];
  const meta = new Map<string, Omit<Card, "x" | "y">>();
  const edgeMeta = new Map<string, Omit<Edge, "d">>();
  const portSide = (side: "WEST" | "EAST") => ({ "elk.port.side": side });

  const addCard = (id: string, card: Omit<Card, "x" | "y">, cols: Column[]) => {
    meta.set(id, card);
    children.push({
      id,
      width: card.w,
      height: card.h,
      layoutOptions: { "elk.portConstraints": "FIXED_POS" },
      ports: cols.flatMap((c, i) => [
        { id: `${id}:${c.name}:in`, x: -1, y: rowY(i), width: 1, height: 1, layoutOptions: portSide("WEST") },
        { id: `${id}:${c.name}:out`, x: card.w, y: rowY(i), width: 1, height: 1, layoutOptions: portSide("EAST") },
      ]),
    });
  };

  for (const t of s.tables) {
    const id = `${s.name}.${t.name}`;
    addCard(
      id,
      {
        id,
        kind: "table",
        schema: s.name,
        name: t.name,
        w: widthOf(t.name, t.columns),
        h: HEAD + t.columns.length * ROW + 6,
        table: t,
      },
      t.columns,
    );
  }
  for (const v of s.views) {
    const id = `${s.name}.${v.name}`;
    addCard(
      id,
      {
        id,
        kind: "view",
        schema: s.name,
        name: v.name,
        w: widthOf(v.name, v.columns),
        h: HEAD + v.columns.length * ROW + 6,
        view: v,
      },
      v.columns,
    );
  }

  // A table of another schema shows as a small card beside each table that points to it.
  // One shared card would stack every referrer in one tall column.
  const refCard = (ref: string, child: string) => {
    const id = `${ref}@${child}`;
    if (meta.has(id)) return id;
    const [schema = "", name = ""] = ref.split(".");
    const w = Math.round(Math.max(150, ref.length * 7.4 + 48));
    meta.set(id, { id, kind: "ref", schema, name, w, h: 34, ref });
    children.push({
      id,
      width: w,
      height: 34,
      layoutOptions: { "elk.portConstraints": "FIXED_POS" },
      ports: [{ id: `${id}:out`, x: w, y: 17, width: 1, height: 1, layoutOptions: portSide("EAST") }],
    });
    return id;
  };

  for (const t of s.tables) {
    const child = `${s.name}.${t.name}`;
    for (const fk of t.foreignKeys) {
      const col = fk.columns[0];
      const id = `${child}:${fk.name}`;
      if (fk.ref === child) {
        // A self reference: drawn by hand as a loop on the card's right side.
        edgeMeta.set(id, { id, from: child, to: child, column: col, kind: "self" });
        continue;
      }
      if (fk.ref.startsWith(`${s.name}.`)) {
        edges.push({ id, sources: [`${fk.ref}:${fk.refColumns[0]}:out`], targets: [`${child}:${col}:in`] });
        edgeMeta.set(id, { id, from: fk.ref, to: child, column: col, kind: "fk" });
      } else {
        const from = refCard(fk.ref, child);
        edges.push({ id, sources: [`${from}:out`], targets: [`${child}:${col}:in`] });
        edgeMeta.set(id, { id, from, to: child, column: col, kind: "ref" });
      }
    }
  }
  for (const v of s.views) {
    const view = `${s.name}.${v.name}`;
    for (const base of v.reads) {
      if (base === view) continue;
      const local = meta.get(base)?.kind === "table" || meta.get(base)?.kind === "view";
      const from = local ? base : refCard(base, view);
      const id = `${view}:reads:${base}`;
      edges.push({ id, sources: [local ? base : `${from}:out`], targets: [view] });
      edgeMeta.set(id, { id, from, to: view, kind: "reads" });
    }
  }

  const graph: ElkNode = await elk.layout({
    id: s.name,
    layoutOptions: {
      "elk.algorithm": "layered",
      "elk.direction": "RIGHT",
      "elk.edgeRouting": "ORTHOGONAL",
      "elk.layered.spacing.nodeNodeBetweenLayers": "96",
      "elk.layered.spacing.edgeNodeBetweenLayers": "24",
      "elk.layered.spacing.edgeEdgeBetweenLayers": "12",
      "elk.spacing.nodeNode": "40",
      "elk.spacing.edgeEdge": "12",
      "elk.spacing.edgeNode": "24",
      "elk.spacing.componentComponent": "64",
      "elk.layered.nodePlacement.strategy": "BRANDES_KOEPF",
      "elk.layered.considerModelOrder.strategy": "NODES_AND_EDGES",
      "elk.padding": "[top=32,left=32,bottom=32,right=32]",
    },
    children,
    edges,
  });

  const pos = new Map((graph.children ?? []).map((n) => [n.id, n]));
  const cards: Card[] = [...meta.values()].map((c) => ({ ...c, x: pos.get(c.id)?.x ?? 0, y: pos.get(c.id)?.y ?? 0 }));
  const byId = new Map(cards.map((c) => [c.id, c]));

  const out: Edge[] = [];
  for (const e of (graph.edges ?? []) as ElkExtendedEdge[]) {
    const m = edgeMeta.get(e.id);
    if (!m) continue;
    const d = (e.sections ?? [])
      .map((sec) => roundedPath([sec.startPoint, ...(sec.bendPoints ?? []), sec.endPoint]))
      .join(" ");
    out.push({ ...m, d });
  }
  for (const m of edgeMeta.values()) {
    if (m.kind !== "self") continue;
    const c = byId.get(m.from);
    const t = c?.table;
    if (!c || !t) continue;
    const fk = t.foreignKeys.find((f) => `${m.from}:${f.name}` === m.id);
    const from = t.columns.findIndex((x) => x.name === fk?.refColumns[0]);
    const to = t.columns.findIndex((x) => x.name === m.column);
    const x = c.x + c.w;
    const [y1, y2] = [c.y + rowY(from), c.y + rowY(to)];
    out.push({
      ...m,
      d: roundedPath([
        { x, y: y1 },
        { x: x + 22, y: y1 },
        { x: x + 22, y: y2 },
        { x, y: y2 },
      ]),
    });
  }

  const referencedBy = new Map<string, string[]>();
  for (const other of schemas) {
    if (other.name === s.name) continue;
    for (const t of other.tables) {
      for (const fk of t.foreignKeys) {
        if (!fk.ref.startsWith(`${s.name}.`)) continue;
        const list = referencedBy.get(fk.ref) ?? [];
        const who = `${other.name}.${t.name}`;
        if (!list.includes(who)) list.push(who);
        referencedBy.set(fk.ref, list);
      }
    }
  }

  return {
    schema: s,
    cards,
    edges: out,
    width: Math.ceil((graph.width ?? 0) + 24),
    height: Math.ceil(graph.height ?? 0),
    referencedBy,
  };
}

let cache: Promise<Layout[]> | undefined;
/** Every schema, laid out once per build. */
export function layouts(): Promise<Layout[]> {
  cache ??= Promise.all(schemas.map(layoutSchema));
  return cache;
}

/** The schema as plain Markdown, for the page's text copy. */
export function schemaMarkdown(): string {
  return schemas
    .map((s) => {
      const tables = s.tables.map((t) => {
        const fks = new Map(t.foreignKeys.map((f) => [f.columns[0], f.ref]));
        const cols = t.columns
          .map((c) => {
            const mark = [c.pk && "PK", fks.has(c.name) && `→ ${fks.get(c.name)}`].filter(Boolean).join(", ");
            return `\`${c.name}\` ${shortType(c.type)}${c.nullable ? "?" : ""}${mark ? ` (${mark})` : ""}`;
          })
          .join(", ");
        return `- **${t.name}**: ${cols}`;
      });
      const views = s.views.map(
        (v) => `- **${v.name}** (view of ${v.reads.join(", ")}): ${v.columns.map((c) => `\`${c.name}\``).join(", ")}`,
      );
      return [`## ${s.name}`, "", ...tables, ...views].join("\n");
    })
    .join("\n\n");
}
