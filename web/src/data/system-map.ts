/** The parts of the system and how they connect, for <SystemMap>. Coordinates are in the map's own 760 × 620 units. */
export type Kind = "client" | "own" | "store" | "outside";

export interface Part {
  title: string;
  detail: string;
  icon: string;
  kind: Kind;
  box: [x: number, y: number, width: number, height: number];
}

export interface Link {
  /** In words, for the plain-text page and screen readers. */
  says: string;
  /** The line, as points; corners are rounded when it is drawn. */
  line: [number, number][];
  label?: { text: string; at: [number, number] };
  both?: boolean;
}

export const zones: { title: string; box: [number, number, number, number] }[] = [
  { title: "Clients", box: [8, 8, 744, 104] },
  { title: "One stack", box: [8, 168, 744, 324] },
];

export const parts: Part[] = [
  { title: "Website", detail: "buyers and sellers", icon: "ri:global-line", kind: "client", box: [70, 38, 184, 58] },
  {
    title: "Android app",
    detail: "buyers and sellers",
    icon: "ri:smartphone-line",
    kind: "client",
    box: [288, 38, 184, 58],
  },
  {
    title: "Console",
    detail: "moderators, admins",
    icon: "ri:dashboard-line",
    kind: "client",
    box: [506, 38, 184, 58],
  },
  { title: "imgproxy", detail: "resizes, cached", icon: "ri:image-line", kind: "own", box: [70, 216, 158, 72] },
  {
    title: "Go server",
    detail: "one binary, many modules",
    icon: "ri:server-line",
    kind: "client",
    box: [276, 206, 208, 92],
  },
  {
    title: "Agent runtime",
    detail: "runs console turns",
    icon: "ri:robot-2-line",
    kind: "own",
    box: [566, 216, 170, 72],
  },
  {
    title: "Garage",
    detail: "photos, videos, files",
    icon: "ri:folder-image-line",
    kind: "store",
    box: [22, 398, 136, 78],
  },
  { title: "Postgres", detail: "tables, search", icon: "ri:database-2-line", kind: "store", box: [170, 398, 130, 78] },
  { title: "Restate", detail: "flows, events", icon: "ri:git-branch-line", kind: "own", box: [312, 398, 122, 78] },
  { title: "Prometheus", detail: "and Loki", icon: "ri:line-chart-line", kind: "store", box: [462, 398, 126, 78] },
  { title: "Bifrost", detail: "AI gateway", icon: "ri:route-line", kind: "own", box: [600, 398, 138, 78] },
  {
    title: "Outside services",
    detail: "sign-in, push, mail, carriers, payment",
    icon: "ri:cloud-line",
    kind: "outside",
    box: [276, 548, 288, 62],
  },
  {
    title: "Model providers",
    detail: "answer the calls",
    icon: "ri:sparkling-2-line",
    kind: "outside",
    box: [582, 548, 170, 62],
  },
];

export const links: Link[] = [
  {
    says: "Website → Go server: HTTP API",
    line: [
      [200, 96],
      [200, 138],
      [316, 138],
      [316, 204],
    ],
  },
  {
    says: "Android app → Go server: HTTP API and the live socket",
    line: [
      [380, 96],
      [380, 204],
    ],
    label: { text: "HTTP API, live socket", at: [380, 140] },
  },
  {
    says: "Console → Go server: HTTP API",
    line: [
      [560, 96],
      [560, 138],
      [444, 138],
      [444, 204],
    ],
  },
  {
    says: "Website → imgproxy: photos",
    line: [
      [120, 96],
      [120, 214],
    ],
    label: { text: "photos", at: [120, 140] },
  },
  {
    says: "Website and Android app → Garage: uploads",
    line: [
      [40, 112],
      [40, 396],
    ],
    label: { text: "uploads", at: [40, 330] },
  },
  {
    says: "imgproxy → Garage: reads photos",
    line: [
      [120, 288],
      [120, 396],
    ],
  },
  {
    says: "Go server ↔ Agent runtime: turns, and the console calls they make",
    line: [
      [486, 252],
      [564, 252],
    ],
    label: { text: "turns", at: [525, 252] },
    both: true,
  },
  {
    says: "Go server → Garage: files",
    line: [
      [300, 298],
      [300, 340],
      [140, 340],
      [140, 396],
    ],
  },
  {
    says: "Go server → Postgres: every table",
    line: [
      [326, 298],
      [326, 356],
      [235, 356],
      [235, 396],
    ],
    label: { text: "data", at: [235, 376] },
  },
  {
    says: "Go server ↔ Restate: durable flows and events",
    line: [
      [373, 300],
      [373, 396],
    ],
    label: { text: "flows, events", at: [373, 348] },
    both: true,
  },
  {
    says: "Go server → Prometheus and Loki: console monitoring",
    line: [
      [460, 298],
      [460, 356],
      [525, 356],
      [525, 396],
    ],
    label: { text: "health", at: [525, 376] },
  },
  {
    says: "Go server → Bifrost: model calls",
    line: [
      [474, 298],
      [474, 340],
      [640, 340],
      [640, 396],
    ],
  },
  {
    says: "Agent runtime → Bifrost: model calls",
    line: [
      [690, 288],
      [690, 396],
    ],
    label: { text: "model calls", at: [672, 340] },
  },
  {
    says: "Agent runtime → Garage: workspaces",
    line: [
      [736, 252],
      [748, 252],
      [748, 508],
      [90, 508],
      [90, 478],
    ],
  },
  {
    says: "Go server → Outside services",
    line: [
      [448, 298],
      [448, 546],
    ],
  },
  {
    says: "Bifrost → Model providers",
    line: [
      [668, 476],
      [668, 546],
    ],
  },
];
