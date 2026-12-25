import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { parse } from "yaml";
import { fill, type Text as Value } from "../../../scripts/trace/placeholder";

/**
 * The requirement registry in English: docs/registry/requirements.yaml, whose
 * prose is Vietnamese for the thesis, with the texts of requirements.en.yaml
 * in its place, and the trace `make trace` writes next to them. All are read
 * at build time; the build runs in docs/web, so the registry is one directory up.
 */

export interface Flow {
  at?: number;
  text: string;
  br?: string;
  nfr?: string;
  error?: string;
}

export interface UseCase {
  id: string;
  status: string;
  title: string;
  actors: string[];
  secondary?: string[];
  fr?: string[];
  br?: string[];
  nfr?: string[];
  adr?: string[];
  pre?: string;
  post?: string;
  main?: Record<string, string>;
  alt?: Record<string, Flow>;
  exc?: Record<string, Flow>;
  notes?: string;
  gaps?: string[];
}

export interface Entry {
  id: string;
  status?: string;
  title?: string;
  text: string;
  attr?: string;
  module?: string;
  uc?: string[];
}

interface Raw {
  groups: Record<string, string>;
  actors: Record<string, string>;
  uc: UseCase[];
  fr: Entry[];
  br: Entry[];
  nfr: Entry[];
  adr: Entry[];
}

export interface TraceRef {
  file: string;
  line: number;
  kind: "code" | "test" | "api";
  flows: string[];
}

interface Trace {
  server: { repo: string; commit: string };
  refs: Record<string, TraceRef[]>;
  coverage: Record<string, { code: number; tests: number; flows: Record<string, boolean> }>;
  api: Record<string, string[]>;
  values: Record<string, Value>;
}

const dir = resolve(process.cwd(), "../registry");
export const trace = JSON.parse(readFileSync(`${dir}/trace.json`, "utf8")) as Trace;

type Tree = Record<string, unknown>;

const read = (name: string) => parse(readFileSync(`${dir}/${name}`, "utf8"));
const isTree = (v: unknown): v is Tree => typeof v === "object" && v !== null && !Array.isArray(v);

/** The prose of an entry; its other strings are IDs, codes and states. */
const PROSE = ["pre", "post", "notes", "main", "alt", "exc", "gaps", "text", "attr"];

/** v with each text replaced by its translation in en; one that only one side has fails the build. */
function translated(v: unknown, en: unknown, at: string): unknown {
  const fail = (): never => {
    throw new Error(`registry: ${at} is not the same shape in requirements.yaml and requirements.en.yaml`);
  };
  if (typeof v === "string") return typeof en === "string" ? en : fail();
  if (Array.isArray(v)) {
    return Array.isArray(en) && en.length === v.length ? v.map((x, i) => translated(x, en[i], `${at}.${i}`)) : fail();
  }
  if (!isTree(v)) return fail();
  if (typeof v.vi === "string") return translated(v.vi, en, at);
  // A flow: the translation is its text, and its step, rule and error stay.
  if (typeof v.text === "string") return { ...v, text: translated(v.text, en, at) };
  if (!isTree(en) || Object.keys(en).length !== Object.keys(v).length) return fail();
  return Object.fromEntries(Object.entries(v).map(([k, x]) => [k, translated(x, en[k], `${at}.${k}`)]));
}

/** An entry with its prose and title in English. */
function entry(raw: Tree, en: Tree): Tree {
  const id = raw.id as string;
  const extra = Object.keys(en).find((k) => !PROSE.includes(k) || raw[k] === undefined);
  if (extra) throw new Error(`registry: ${id}.${extra} is in requirements.en.yaml only`);
  const out: Tree = { ...raw };
  for (const k of PROSE) if (raw[k] !== undefined) out[k] = translated(raw[k], en[k], `${id}.${k}`);
  if (raw.title) out.title = english(raw.title as Tree, id);
  return out;
}

function english(t: Tree, at: string): string {
  if (typeof t.en !== "string") throw new Error(`registry: ${at} has no en in requirements.yaml`);
  return t.en;
}

function load(): Raw {
  const raw = read("requirements.yaml") as Record<string, Tree | Tree[]>;
  const en = read("requirements.en.yaml") as Record<string, Tree>;
  const names = (o: Tree) => Object.fromEntries(Object.entries(o).map(([k, t]) => [k, english(t as Tree, k)]));
  const kinds = ["uc", "fr", "br", "nfr", "adr"];
  const entries = kinds.map((k) => [k, (raw[k] as Tree[]).map((e) => entry(e, en[e.id as string] ?? {}))] as const);
  const ids = new Set(entries.flatMap(([, list]) => list.map((e) => e.id)));
  const unknown = Object.keys(en).find((id) => !ids.has(id));
  if (unknown) throw new Error(`registry: ${unknown} is in requirements.en.yaml only`);
  return filled({
    groups: names(raw.groups as Tree),
    actors: names(raw.actors as Tree),
    ...Object.fromEntries(entries),
  }) as Raw;
}

/**
 * v with its placeholders, such as {catalog.MaxOnSale}, replaced by the
 * server's values that `make trace` read into trace.json. A placeholder
 * trace.json lacks fails the build, so the site never shows one.
 */
function filled(v: unknown): unknown {
  if (typeof v === "string") {
    return fill(v, trace.values ?? {}, "en", (key) => {
      throw new Error(`registry: {${key}} has no value in trace.json; run make trace`);
    });
  }
  if (Array.isArray(v)) return v.map(filled);
  if (isTree(v)) return Object.fromEntries(Object.entries(v).map(([k, x]) => [k, filled(x)]));
  return v;
}

export const registry = load();

export const groupOf = (id: string) => id.split("-")[1];

export function useCases(group?: string): UseCase[] {
  return registry.uc.filter((u) => u.status !== "retired" && (!group || groupOf(u.id) === group));
}

const all = new Map<string, UseCase | Entry>(
  [...registry.uc, ...registry.fr, ...registry.br, ...registry.nfr, ...registry.adr].map((x) => [x.id, x]),
);

export function find(id: string): UseCase | Entry {
  const it = all.get(id);
  if (!it) throw new Error(`${id} is not in registry/requirements.yaml`);
  return it;
}

export function label(id: string): string {
  const it = find(id);
  return it.title ?? (it as Entry).text;
}

/** Where on the site an ID is described. */
export function hrefOf(id: string): string {
  const page = id.startsWith("UC-") ? "use-cases" : "rules";
  return `/en/requirements/${page}#${id.toLowerCase()}`;
}

/** A GitHub link to the line, at the commit the trace was built from. */
export function sourceUrl(ref: TraceRef): string {
  const { repo, commit } = trace.server;
  const path = ref.file.replace(/^server\//, "");
  return `${repo}/blob/${commit}/${path}${ref.line ? `#L${ref.line}` : ""}`;
}

/** The "METHOD /path" operations whose x-uc names uc, from the OpenAPI spec. */
export function apiOf(uc: string): string[] {
  return trace.api?.[uc] ?? [];
}

export function refsOf(id: string): TraceRef[] {
  return trace.refs[id] ?? [];
}

/** Error code → the exception flows that end on it, with their rules. */
export function errorCodes(): Map<string, { uc: string; flow: string; br?: string }[]> {
  const out = new Map<string, { uc: string; flow: string; br?: string }[]>();
  for (const u of useCases()) {
    for (const [flow, f] of Object.entries(u.exc ?? {})) {
      if (!f.error) continue;
      out.set(f.error, [...(out.get(f.error) ?? []), { uc: u.id, flow, br: f.br }]);
    }
  }
  return new Map([...out].sort(([a], [b]) => a.localeCompare(b)));
}

export const REQ_STRINGS = {
  status: { untraced: "Not traced", planned: "Planned", doing: "In progress", done: "Done", retired: "Retired" },
  statusLabel: "Status",
  actors: "Actors",
  secondary: "Supporting",
  pre: "Precondition",
  post: "Postcondition",
  main: "Main flow",
  alt: "Alternate flows",
  exc: "Exception flows",
  step: "Step",
  flow: "Flow",
  text: "What happens",
  error: "Error code",
  tested: "Tested",
  rules: "Related",
  api: "Endpoints",
  code: "Implemented in",
  tests: "Tested by",
  gaps: "Where the code differs",
  noSpec: "Not specified yet.",
  useCase: "Use case",
  title: "Title",
  id: "ID",
  refs: "Code / tests",
  flowsTested: "E flows tested",
  attr: "Quality",
  module: "Module",
  ucs: "Use cases",
} as const;
