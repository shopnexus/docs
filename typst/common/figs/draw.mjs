// Clean figures as plain SVG that Typst embeds: tinted zones, white cards,
// orthogonal arrows. Font Be Vietnam Pro (common/fonts). No dependencies.

export const font = "Be Vietnam Pro";
export const ink = "#1f2933", soft = "#5f6b7a", line = "#55606e";

// Muted tints: fill, border, title colour.
export const tone = {
  teal: { fill: "#e7f3f1", stroke: "#7fb3aa", text: "#2f6f66" },
  slate: { fill: "#eef1f6", stroke: "#9aa7ba", text: "#4a5b73" },
  indigo: { fill: "#eff0f8", stroke: "#a3a7cf", text: "#4f548c" },
  gray: { fill: "#f2f3f4", stroke: "#a9afb6", text: "#525a63" },
  sand: { fill: "#f5f3ec", stroke: "#bdb59f", text: "#625c49" },
};

const esc = (s) => String(s).replace(/&/g, "&amp;").replace(/</g, "&lt;");

// Rough text width for layout: Be Vietnam Pro averages about 0.56 em.
export const textWidth = (s, size, weight = 400) => s.length * size * (weight >= 600 ? 0.6 : 0.56);

export function sheet(width, height) {
  const out = [];
  let open = false;
  const defs =
    `<defs><marker id="a" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse">` +
    `<path d="M0,1 L9,5 L0,9 z" fill="${line}"/></marker></defs>`;

  const api = {
    text(x, y, s, { size = 26, color = ink, weight = 400, anchor = "middle", halo = false } = {}) {
      const h = halo ? ` stroke="#ffffff" stroke-width="6" stroke-linejoin="round" paint-order="stroke"` : "";
      out.push(
        `<text x="${x}" y="${y}" font-family="${font}" font-size="${size}" font-weight="${weight}" fill="${color}"` +
          ` text-anchor="${anchor}" dominant-baseline="middle"${h}>${esc(s)}</text>`,
      );
    },
    // A tinted area with its title at the top left.
    zone(x, y, w, h, t, title, { dash = false, sub } = {}) {
      const d = dash ? ` stroke-dasharray="9 7"` : "";
      out.push(`<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="14" fill="${dash ? "#ffffff" : t.fill}" stroke="${t.stroke}" stroke-width="2"${d}/>`);
      if (title) api.text(x + 20, y + 26, title, { size: 24, weight: 600, color: t.text, anchor: "start" });
      if (sub) api.text(x + 20 + textWidth(title, 24, 600) + 14, y + 26, sub, { size: 22, color: soft, anchor: "start" });
    },
    // A white card with a title and optional second line.
    card(x, y, w, h, title, sub, { size = 25, subSize = 22, dash = false, fill = "#ffffff", stroke = "#b9c0c8", accent } = {}) {
      const d = dash ? ` stroke-dasharray="8 6"` : "";
      out.push(`<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="10" fill="${fill}" stroke="${stroke}" stroke-width="1.8"${d}/>`);
      if (accent) out.push(`<rect x="${x}" y="${y + 10}" width="5" height="${h - 20}" rx="2.5" fill="${accent}"/>`);
      const cy = y + h / 2;
      if (sub) {
        api.text(x + w / 2, cy - subSize * 0.62, title, { size, weight: 600 });
        api.text(x + w / 2, cy + size * 0.62, sub, { size: subSize, color: soft });
      } else api.text(x + w / 2, cy, title, { size: size * 0.9, weight: 500 });
    },
    // A polyline with an arrowhead at the end ("end"), both ends ("both") or none.
    arrow(points, { mark = "end", dash = false, label, at, dx = 0, dy = 0, anchor = "middle", size = 22 } = {}) {
      const d = "M" + points.map((p) => p.join(",")).join(" L");
      const m = (mark === "end" || mark === "both" ? ` marker-end="url(#a)"` : "") + (mark === "both" ? ` marker-start="url(#a)"` : "");
      out.push(`<path d="${d}" fill="none" stroke="${line}" stroke-width="2"${dash ? ` stroke-dasharray="7 6"` : ""} stroke-linejoin="round"${m}/>`);
      if (label) {
        const [lx, ly] = at ?? mid(points);
        api.text(lx + dx, ly + dy, label, { size, color: soft, anchor, halo: true });
      }
    },
    // Raw markup, for slide-only extras such as moving tokens.
    raw(s) {
      out.push(s);
    },
    // A build step for slides: what follows shows t seconds after the slide opens.
    step(t) {
      if (open) out.push("</g>");
      out.push(`<g class="in" style="--d:${t}s">`);
      open = true;
    },
    svg() {
      if (open) out.push("</g>"), (open = false);
      return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${width} ${height}" width="${width}" height="${height}">\n${defs}\n${out.join("\n")}\n</svg>\n`;
    },
    async save(name) {
      await Bun.write(new URL(`../assets/figs/${name}.svg`, import.meta.url), api.svg());
    },
  };
  return api;
}

// Midpoint along a polyline.
function mid(points) {
  const segs = points.slice(1).map((p, i) => Math.hypot(p[0] - points[i][0], p[1] - points[i][1]));
  let left = segs.reduce((a, b) => a + b) / 2, i = 0;
  while (left > segs[i]) left -= segs[i++];
  const [a, b] = [points[i], points[i + 1]], t = left / segs[i];
  return [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t];
}
