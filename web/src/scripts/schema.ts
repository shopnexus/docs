// The database schema page (components/schema/schema-explorer.astro): picks a schema,
// pans and zooms its diagram, and selects a table to show its details.

const MIN = 0.15;
const MAX = 2;
const clamp = (v: number, a: number, b: number) => Math.min(b, Math.max(a, v));

export function initSchemaExplorer() {
  const root = document.querySelector<HTMLElement>("[data-erd]");
  if (!root || root.dataset.ready) return;
  root.dataset.ready = "true";

  const $ = <T extends Element>(sel: string, el: ParentNode = root) => el.querySelector<T>(sel);
  const $$ = <T extends Element>(sel: string, el: ParentNode = root) => [...el.querySelectorAll<T>(sel)];
  const stage = $<HTMLElement>("[data-erd-stage]") as HTMLElement;
  const drawer = $<HTMLElement>("[data-erd-drawer]") as HTMLElement;
  const zoomLabel = $<HTMLElement>("[data-erd-zoom]") as HTMLElement;
  const select = $<HTMLSelectElement>("[data-erd-select]") as HTMLSelectElement;
  const search = $<HTMLInputElement>("[data-erd-search]") as HTMLInputElement;
  const results = $<HTMLOListElement>("[data-erd-results]") as HTMLOListElement;
  const worlds = new Map($$<HTMLElement>("[data-world]").map((w) => [w.dataset.world as string, w]));

  let world: HTMLElement | undefined;
  let selected: string | undefined;
  const view = { s: 1, x: 0, y: 0 };

  const apply = () => {
    if (!world) return;
    world.style.transform = `translate(${view.x}px, ${view.y}px) scale(${view.s})`;
    zoomLabel.textContent = `${Math.round(view.s * 100)}%`;
  };
  // The drawer covers the stage's right side on wide screens, so centring leaves it out.
  const visibleWidth = () => {
    const w = stage.clientWidth;
    return !drawer.hidden && window.matchMedia("(min-width: 900px)").matches ? w - drawer.offsetWidth - 16 : w;
  };

  // Fits the diagram, but never below a readable scale: a tall one then starts at its top.
  const fit = (readable = 0.7) => {
    if (!world) return;
    const W = Number(world.dataset.w);
    const H = Number(world.dataset.h);
    const w = visibleWidth();
    const h = stage.clientHeight;
    view.s = clamp(Math.min((w - 48) / W, (h - 96) / H, 1), Math.min(readable, MAX), MAX);
    view.x = W * view.s < w ? (w - W * view.s) / 2 : 24;
    view.y = H * view.s < h - 96 ? (h - H * view.s) / 2 : 56;
    apply();
  };

  const zoomAt = (factor: number, px = visibleWidth() / 2, py = stage.clientHeight / 2) => {
    const s = clamp(view.s * factor, MIN, MAX);
    view.x = px - (px - view.x) * (s / view.s);
    view.y = py - (py - view.y) * (s / view.s);
    view.s = s;
    apply();
  };

  // On a narrow screen the drawer is a bottom sheet, so the card goes in the space above it.
  const visibleHeight = () => {
    const h = stage.clientHeight;
    return !drawer.hidden && !window.matchMedia("(min-width: 900px)").matches ? h - drawer.offsetHeight - 8 : h;
  };

  const centerOn = (card: HTMLElement) => {
    view.s = clamp(view.s, 0.75, 1);
    view.x = visibleWidth() / 2 - (card.offsetLeft + card.offsetWidth / 2) * view.s;
    // A card taller than the view starts at its top; a shorter one sits in the middle.
    view.y =
      card.offsetHeight * view.s > visibleHeight() - 112
        ? 56 - card.offsetTop * view.s
        : visibleHeight() / 2 - (card.offsetTop + card.offsetHeight / 2) * view.s;
    apply();
  };

  // Lights up a card's lines and neighbours; `sticky` is a click, otherwise a hover.
  const light = (id: string | undefined, col?: string) => {
    if (!world) return;
    const edges = $$<SVGPathElement>(".erd-edge", world);
    const near = new Set<string>();
    for (const e of edges) {
      const on =
        !!id && (col ? e.dataset.to === id && e.dataset.col === col : e.dataset.from === id || e.dataset.to === id);
      e.classList.toggle("is-on", on);
      if (on) {
        near.add(e.dataset.from as string);
        near.add(e.dataset.to as string);
        e.parentNode?.appendChild(e);
      }
    }
    for (const c of $$<HTMLElement>("[data-card]", world)) {
      c.classList.toggle("is-near", near.has(c.dataset.card as string) && c.dataset.card !== id);
    }
  };

  const choose = (id: string | undefined) => {
    selected = id;
    root.classList.toggle("has-selection", !!id);
    for (const c of $$<HTMLElement>("[data-card]")) c.classList.toggle("is-selected", c.dataset.card === id);
    for (const d of $$<HTMLElement>("[data-detail]")) d.hidden = d.dataset.detail !== id;
    drawer.hidden = !id;
    if (id) drawer.scrollTop = 0;
    light(id);
  };

  const show = (schema: string) => {
    const next = worlds.get(schema);
    if (!next) return false;
    if (next !== world) {
      if (world) world.hidden = true;
      world = next;
      world.hidden = false;
      choose(undefined);
      fit();
    }
    select.value = schema;
    for (const a of $$<HTMLElement>("[data-schema]")) {
      a.classList.toggle("is-active", a.dataset.schema === schema);
      if (a.dataset.schema === schema) a.setAttribute("aria-current", "true");
      else a.removeAttribute("aria-current");
    }
    return true;
  };

  /** `schema` or `schema.table`, as in the URL hash. */
  const route = (target: string) => {
    const [schema = "", table] = target.split(".");
    if (!show(schema) && !show([...worlds.keys()][0] ?? "")) return;
    const card = table && world ? $<HTMLElement>(`[data-card="${CSS.escape(target)}"]:not(.is-ref)`, world) : null;
    if (card) {
      choose(target);
      centerOn(card);
    } else if (selected) choose(undefined);
  };
  const go = (target: string) => {
    history.replaceState(null, "", `#${target}`);
    route(target);
  };

  // Pan with one pointer, pinch with two; a press that barely moves is a click.
  const pointers = new Map<number, { x: number; y: number }>();
  let moved = 0;
  let pinch = 0;
  const spread = () => {
    const [a, b] = [...pointers.values()];
    return a && b ? Math.hypot(a.x - b.x, a.y - b.y) : 0;
  };
  stage.addEventListener("pointerdown", (e) => {
    moved = 0;
    if ((e.target as Element).closest(".erd-tools, .erd-drawer, .erd-legend")) return;
    pointers.set(e.pointerId, { x: e.clientX, y: e.clientY });
    if (pointers.size === 2) {
      pinch = spread();
    }
  });
  stage.addEventListener("pointermove", (e) => {
    const p = pointers.get(e.pointerId);
    if (!p) return;
    const dx = e.clientX - p.x;
    const dy = e.clientY - p.y;
    p.x = e.clientX;
    p.y = e.clientY;
    moved += Math.abs(dx) + Math.abs(dy);
    if (moved > 4 && !stage.hasPointerCapture(e.pointerId)) {
      stage.setPointerCapture(e.pointerId);
      stage.classList.add("is-panning");
    }
    if (pointers.size === 2) {
      const [a, b] = [...pointers.values()] as [{ x: number; y: number }, { x: number; y: number }];
      const d = spread();
      const r = stage.getBoundingClientRect();
      if (pinch) zoomAt(d / pinch, (a.x + b.x) / 2 - r.left, (a.y + b.y) / 2 - r.top);
      pinch = d;
    } else if (moved > 4) {
      view.x += dx;
      view.y += dy;
      apply();
    }
  });
  const release = (e: PointerEvent) => {
    pointers.delete(e.pointerId);
    if (pointers.size < 2) pinch = 0;
    if (!pointers.size) stage.classList.remove("is-panning");
  };
  stage.addEventListener("pointerup", release);
  stage.addEventListener("pointercancel", release);

  stage.addEventListener("click", (e) => {
    if (moved > 4) return;
    const t = e.target as Element;
    const goto = t.closest<HTMLElement>("[data-goto]");
    if (goto) {
      e.preventDefault();
      go(goto.dataset.goto as string);
      return;
    }
    if (t.closest(".erd-tools, .erd-drawer, .erd-legend")) return;
    const card = t.closest<HTMLElement>("[data-card]");
    const id = card?.dataset.card;
    if (id && id !== selected) go(id);
    else if (!card && selected) go(world?.dataset.world as string);
  });

  // A mouse wheel or a pinch zooms; a trackpad's two-finger scroll pans.
  stage.addEventListener(
    "wheel",
    (e) => {
      if ((e.target as Element).closest(".erd-drawer")) return;
      e.preventDefault();
      const r = stage.getBoundingClientRect();
      const wheel = e.deltaMode === 1 || (e.deltaX === 0 && Number.isInteger(e.deltaY) && Math.abs(e.deltaY) >= 40);
      if (e.ctrlKey || wheel) {
        const k = e.ctrlKey ? 0.01 : 0.0015;
        zoomAt(Math.exp(-e.deltaY * (e.deltaMode === 1 ? 0.05 : k)), e.clientX - r.left, e.clientY - r.top);
      } else {
        view.x -= e.deltaX;
        view.y -= e.deltaY;
        apply();
      }
    },
    { passive: false },
  );

  stage.addEventListener("pointerover", (e) => {
    if (selected || pointers.size) return;
    const t = e.target as Element;
    const card = t.closest<HTMLElement>("[data-card]");
    const row = t.closest<HTMLElement>(".erd-row.is-fk");
    light(card?.dataset.card, row?.dataset.col);
  });
  stage.addEventListener("pointerleave", () => {
    if (!selected) light(undefined);
  });

  for (const b of $$<HTMLButtonElement>("[data-zoom]")) {
    b.addEventListener("click", () => {
      const z = b.dataset.zoom;
      if (z === "in") zoomAt(1.25);
      else if (z === "out") zoomAt(0.8);
      else if (z === "reset") zoomAt(1 / view.s);
      else fit(MIN);
    });
  }
  $<HTMLElement>("[data-erd-close]")?.addEventListener("click", () => go(world?.dataset.world as string));

  stage.addEventListener("keydown", (e) => {
    if ((e.target as Element).closest("input, .erd-drawer")) return;
    if (e.key === "+" || e.key === "=") zoomAt(1.25);
    else if (e.key === "-") zoomAt(0.8);
    else if (e.key === "0") fit(MIN);
    else if (e.key === "Escape" && selected) go(world?.dataset.world as string);
    else return;
    e.preventDefault();
  });

  select.addEventListener("change", () => go(select.value));
  window.addEventListener("hashchange", () => route(decodeURIComponent(location.hash.slice(1))));

  // Search over every table and column of every schema.
  const index = $$<HTMLElement>("[data-card]:not(.is-ref)").map((c) => ({
    id: c.dataset.card as string,
    cols: $$<HTMLElement>(".erd-row", c).map((r) => r.dataset.col as string),
  }));
  const runSearch = () => {
    const q = search.value.trim().toLowerCase();
    results.replaceChildren();
    results.hidden = !q;
    if (!q) return;
    const hits: { id: string; col?: string; rank: number }[] = [];
    for (const t of index) {
      const name = t.id.split(".")[1] ?? "";
      if (name.includes(q)) hits.push({ id: t.id, rank: name.startsWith(q) ? 0 : 1 });
      for (const col of t.cols) if (col.includes(q)) hits.push({ id: t.id, col, rank: col === q ? 2 : 3 });
    }
    hits.sort((a, b) => a.rank - b.rank || a.id.localeCompare(b.id));
    for (const h of hits.slice(0, 40)) {
      const li = document.createElement("li");
      const b = document.createElement("button");
      b.type = "button";
      b.dataset.goto = h.id;
      if (h.col) b.dataset.col = h.col;
      const [schema = "", table = ""] = h.id.split(".");
      b.innerHTML = `<span class="erd-hit-name"></span><span class="erd-hit-meta"></span>`;
      (b.firstChild as HTMLElement).textContent = h.col ? `${table}.${h.col}` : table;
      (b.lastChild as HTMLElement).textContent = schema;
      li.append(b);
      results.append(li);
    }
    if (!hits.length) {
      const li = document.createElement("li");
      li.className = "erd-empty";
      li.textContent = "Nothing matches.";
      results.append(li);
    }
  };
  search.addEventListener("input", runSearch);
  search.addEventListener("keydown", (e) => {
    if (e.key === "Enter") results.querySelector<HTMLButtonElement>("button")?.click();
    if (e.key === "Escape") {
      search.value = "";
      runSearch();
    }
  });
  results.addEventListener("click", (e) => {
    const b = (e.target as Element).closest<HTMLElement>("[data-goto]");
    if (!b) return;
    go(b.dataset.goto as string);
    // A column hit flashes its row.
    const row =
      b.dataset.col && world
        ? $<HTMLElement>(
            `[data-card="${CSS.escape(b.dataset.goto as string)}"] [data-col="${CSS.escape(b.dataset.col)}"]`,
            world,
          )
        : null;
    row?.classList.remove("is-hit");
    void row?.offsetWidth;
    row?.classList.add("is-hit");
  });

  new ResizeObserver(() => apply()).observe(stage);
  route(decodeURIComponent(location.hash.slice(1)));
}
