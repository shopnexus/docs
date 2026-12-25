// Glossary for <Term id="…"> hovercards and the Glossary page.

export type GlossaryCategory = "marketplace" | "architecture" | "api";

export interface GlossaryEntry {
  id: string;
  category: GlossaryCategory;
  term: string;
  definition: string;
  related?: string[];
}

const e = (
  id: string,
  category: GlossaryCategory,
  [term, definition]: [string, string],
  related?: string[],
): GlossaryEntry => ({
  id,
  category,
  term,
  definition,
  ...(related ? { related } : {}),
});

export const glossary: GlossaryEntry[] = [
  e(
    "cod-inspection",
    "marketplace",
    [
      "COD with inspection",
      "The only in-app transaction path: the buyer looks at the item at the door and pays the shipper the price and shipping only if they accept it.",
    ],
    ["waybill", "refusal-rate"],
  ),
  e(
    "waybill",
    "marketplace",
    [
      "Waybill",
      "The shipment ShopNexus creates on the seller's own GHTK or GHN account when the seller ships; the carrier collects the COD money on it.",
    ],
    ["cod-inspection"],
  ),
  e("reserved-listing", "marketplace", [
    "Reserved listing",
    "A listing held for one order while its parcel is on the way; it stays public, and the seller cannot edit, hide or delete it.",
  ]),
  e(
    "refusal-rate",
    "marketplace",
    [
      "Failed COD orders",
      "A buyer's COD orders of the last 90 days that were refused or returned, shown to the buyer in their reputation.",
    ],
    ["cod-inspection"],
  ),
  e(
    "nearby-feed",
    "marketplace",
    ["Nearby feed", "Active listings within 50 km of the viewer by default, ranked by distance and freshness."],
    ["boost"],
  ),
  e(
    "boost",
    "marketplace",
    [
      "Boost",
      "A paid package that moves a listing to the top of the newest order once a day for 3 or 7 days. The card keeps its posted time and shows a Boosted mark.",
    ],
    ["nearby-feed", "seller-plan"],
  ),
  e(
    "seller-plan",
    "marketplace",
    [
      "Seller plan",
      "Plus or Shop, paid one 30-day term at a time and renewed by buying it again. Each term carries plan boosts that boost a listing at once for nothing. Basic is the free plan.",
    ],
    ["boost"],
  ),
  e("modular-monolith", "architecture", [
    "Modular monolith",
    "One server binary split into modules that each own their tables and call each other only through services.",
  ]),
  e(
    "durable-flow",
    "architecture",
    ["Durable flow", "A use case run as a Restate service, whose steps are journaled so it finishes after a crash."],
    ["outbox", "sign-in-flow"],
  ),
  e(
    "outbox",
    "architecture",
    [
      "Outbox",
      "The events table that a module writes in the same transaction as the change, and that a bus drains into Restate.",
    ],
    ["durable-flow"],
  ),
  e(
    "aggregate",
    "architecture",
    ["Aggregate", "The unit a module reads and saves whole in one transaction, such as an account or a listing."],
    ["write-id"],
  ),
  e(
    "write-id",
    "architecture",
    ["Write ID", "The ID of the last write to an aggregate, used to detect concurrent writes and recognise a retry."],
    ["aggregate"],
  ),
  e(
    "sign-in-flow",
    "architecture",
    [
      "SignIn flow",
      "The durable Restate flow that takes a proven identity (a phone number, a Google account or an email code) and finds or creates the account and that identity.",
    ],
    ["durable-flow"],
  ),
  e("screen-view", "architecture", [
    "Screen view",
    "One GET endpoint that returns everything one app screen shows, composed from other modules' services.",
  ]),
  e("search-understanding", "architecture", [
    "Search understanding",
    "The language model's reading of a query into boosts and demotes, checked against real data and cached for 7 days.",
  ]),
  e("upload", "architecture", [
    "Upload",
    "A photo or video the client puts straight into the object store through a presigned URL, which the server then attaches and processes.",
  ]),
  e("push-token", "architecture", [
    "Push token",
    "The FCM token of a phone or browser, tied to one sign-in session and deleted when that session ends.",
  ]),
  e(
    "otlp",
    "architecture",
    ["OTLP", "The OpenTelemetry protocol the server uses to export logs, traces and metrics to a collector."],
    ["trace-id"],
  ),
  e(
    "idempotency-key",
    "api",
    [
      "Idempotency-Key",
      "A UUID header, made once per user action and reused on retry, that makes a repeated request return the first run's result.",
    ],
    ["durable-flow"],
  ),
  e("cursor", "api", ["Cursor", "The next_cursor value of one page, passed back to fetch the next page of a list."]),
  e(
    "error-code",
    "api",
    ["Error code", "The stable snake_case code in an error body that the app maps to its own text."],
    ["trace-id"],
  ),
  e(
    "trace-id",
    "api",
    ["Trace ID", "The ID in every error body and in the Trace-Id header that finds a request in logs and traces."],
    ["otlp"],
  ),
  e("stream-hint", "api", [
    "Stream event",
    "An update on the /v1/ws WebSocket that carries only IDs and tells the open app or website to reload what it shows.",
  ]),
];
