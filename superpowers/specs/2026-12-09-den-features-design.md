# den features in the console agent (2026-12-09)

ShopNexus runs den v0.2.1. The console agent already uses attachments, vision
and `view`, egress asks, secrets, compaction, `/btw`, subagents, decisions
and rate limits. This plan adds the rest: memory, guard, web search, skills,
MCP sources, plugins, background tools and files the agent sends.

Decided with the user on 2026-12-09:

- Web search: a self-hosted SearXNG, a new service in compose and the chart.
- Guard: hide customers' personal data only (no injection classifier).
- Skills, plugins and MCP servers: an admin installs them for the whole org
  and turns them on per agent. Moderators use what their agent has. MCP
  tokens belong to the org.

Order of work for each phase: Superdesign mockup, then the server (spec,
migration, code), then the console, then docs (`docs/web/.../agent/*.mdx`).

## 1. Memory

- Notes per staff member, shared by every agent that has memory on. A new
  runtime setting `memory` (default on for the console assistant).
- Table `agent_memory_notes(member_id, id text(16), text, created_at,
  deleted_at)`. `client.NewMemory` handles `memory update`: delete and add in
  one transaction, ids minted by the server, `agent.MemoryBytes` against
  den's budget (4KB), `client.MemoryFull` when it would not fit.
- The turn sends `memory_tool: true` and puts the member's live notes on the
  conversation's first user message. When they changed since (another chat
  saved one), the next user message carries the new set.
- Console: a chip under the answer, "Remembered: …" or "Forgot: …", with
  Undo (soft delete, or restore). A Memory page under the member's menu
  lists the notes, with delete.

## 2. Guard: hide personal data

- A Guardrails setting `hide_personal_data` (org-wide, on by default).
  When on, each turn sends `guard` and `client.Guard` checks each command's
  output.
- The check finds phone numbers, emails, bank account and ID card numbers,
  and the street part of addresses, by pattern. It returns them as
  `secrets` with stable names per conversation (`PHONE_1` is always the same
  number), so the model reads `[hidden: PHONE_1]`, can compare two values,
  and can still pass one to a command as `$PHONE_1`.
- The values are stored per conversation like a staff member's secrets
  (sealed, `kind = 'guard'`), and sent in `secrets` on later turns.
- Console: the existing secret chip shows the mark. A member who may open
  the conversation can reveal a guard value, since staff see this data on
  the record's page anyway. The Guardrails page shows the toggle and how
  many values it hid.

## 3. Web search (SearXNG)

- A `searxng` service in compose and the chart, JSON output on, reached only
  by the server (NetworkPolicy). Its settings file is shared by both.
- A runtime setting `web_search` that needs `egress`. When on, the turn gets
  a `web` source with one read-only tool, `search query → {results[]:
  {title, url, snippet}}`. den's `fetch` reads a page.
- A host that appeared in this turn's search results is allowed without
  asking: the egress ask handler checks the turn's results first.
- Console: the `search` call shows as "Searched the web: <query>" with the
  result list, like other tool cards.

## 2b. Files the agent makes (files to a tool)

Decided 2026-12-09: the agent makes files for the staff member (a report as
Excel, Word, PowerPoint or PDF, a CSV export, a chart) and sends them into
the chat. It never writes skills.

- A tool beside `shopnexus`, `files send file=<path> [name=…]`, whose `file`
  field is a `client.File` (a workspace path). The handler reads the bytes
  with `File.Open`, keeps them in Garage as an agent file of the
  conversation (the same table as a member's attachment, marked as the
  agent's, with its turn and call), and emits `file.sent`. The model reads
  back the name, size and type. A file is at most 50MB.
- Console: a file card under the answer (type icon, name, size, Download;
  an image or a PDF opens in the preview the attachments already have).
  The conversation's view lists each turn's sent files, so a reload shows
  them.
- The sandbox needs the converters. ShopNexus builds its own agent image
  `FROM ghcr.io/den-agent/den:<version>` with python3-openpyxl, python3-docx,
  python3-pptx, python3-matplotlib, pandas, LibreOffice without the GUI (for
  PDF), and fonts with Vietnamese (Noto). compose builds it, the chart runs
  it, its tag follows the den release.
- The `<shopnexus>` prompt section says, in two lines, which libraries are
  there, to export PDF with `soffice --headless --convert-to pdf`, and to
  send what the member should get with `files send`.

## 4. Skills

- Admin, Settings › Skills: upload a skill (a folder as a zip, or one
  SKILL.md). The server reads it with den's `skills.Read`, packs it with
  `skills.Bundle`, keeps the bundle in Garage by digest, and shows the
  SKILL.md and its `when` for review. Then install, and turn it on per agent.
- Tables `agent_skills` (name, version, digest, when, requires, source:
  upload or plugin) and `ai_agent_skills` (agent, skill). The set is
  frozen per conversation at its first turn (prompt cache); a change counts
  from the next conversation.
- The turn sends `skills`; `client.SkillURLs` signs a 15-minute GET on
  Garage. The composer's `/` menu lists the agent's skills; the server
  parses the message with `client.ParseSlash` and puts the choice in
  `skills` on the message.

## 4b. The system's docs as a built-in skill

Asked 2026-12-09: staff ask the agent how ShopNexus works (the COD deal,
shipping, sanctions, boosts, the console).

- The docs site publishes `/llms.txt` (each public page's title,
  description and path) and each page as raw Markdown at `<path>.md`, in
  the build both compose's docs service and the cluster's serve. Internal
  pages (`DOCS_INTERNAL`) stay out.
- A periodic job on the server (Restate, keyed by the hour) reads them from
  the docs service, writes a skill `shopnexus-docs`: a SKILL.md with the
  index and `when` ("a staff member asks how ShopNexus works: deals, COD,
  shipping, reports, sanctions, boosts, the console, the agent"), and the
  English pages as files. It packs it with `skills.Bundle`; a new digest is
  stored in Garage and replaces the skill's row (source `docs`).
- It is on for the console assistant by default and listed with the
  agent's other skills. The model searches the files with `rg` and links
  the page it used, the Vietnamese one when it exists, so the answer shows
  docs sources the way web search shows its sources.
- The docs service's URL is a server setting (compose and the cluster name
  it differently).

## 5. MCP servers

- Admin, Settings › Tools › MCP servers: add a remote server (URL, transport
  http or sse, headers with a token, sealed). The server connects with the
  go-sdk, lists its tools (`mcpsource.New`), and shows them with their
  read-only hints. stdio servers are not supported (no place to run them).
- Turned on per agent, like capabilities. Each turn opens a session per
  server (cached per replica) and adds the source.
- A tool without `readOnlyHint` waits for approval, as the console's own
  changes do: `mcpsource.Gate` stores the request in `agent_approvals` with
  source `mcp`, and the approve action runs the MCP call and sends its
  result as the decision. Read-only tools reach subagents.
- `mcpsource.Upload` stores an image or a blob a tool returns as an
  attachment in Garage.

## 6. Plugins

- Admin, Settings › Plugins: add a marketplace (a GitHub repo with
  `.claude-plugin/marketplace.json`, such as Claude Code's official one) or
  upload a plugin as a zip. The server fetches the plugin's files at a
  pinned commit (GitHub's tarball, so it needs egress to github.com and
  codeload.github.com), reads them with `plugin.Read`, packs them with
  `plugin.Pack`, and keeps the bundle in Garage.
- The review page is the permission list, from `Report()` and `Needs`:
  its skills, its MCP servers (http only), the hosts it reaches, the secrets
  it needs (fields to fill, stored sealed for the org), the full text of any
  context, and what den does not run (hooks, agents, stdio MCP). One accept
  installs that version. A new version is reviewed again.
- Turned on per agent. The turn sends `plugins` (skills as `plugin:skill`,
  the approved context), adds the plugin's hosts to `egress.hosts` and its
  secrets to `secrets`; `client.PluginURLs` signs the bundle's GET. Its http
  MCP servers join as sources (phase 5).
- Superdesign is the test case: its skill runs the `superdesign` CLI through
  npx and needs its API token as a secret and its API hosts.

## 7. Background tools

- An operation marked `x-background: true` in the spec becomes a background
  tool (`Spec.Background`); an MCP tool can be marked background in its
  server's page. No console operation qualifies today, so nothing is marked
  yet: the mapping exists for the first slow tool.

## Not in this plan

Skills the agent writes (the user said no), plugin hooks and agents (den has none), stdio MCP servers, per-member
installs and OAuth for MCP, a prompt-injection classifier.
