---
name: mcp
description: "MCP server catalog entries - MCP.md recipes that give agents typed tool access to external systems (Excel, PowerPoint, GitHub, HubSpot, Slack)."
type: domain
building_blocks:
  servers: "One subfolder per MCP server. Currently: xls/ (Excel workbook read/write via Apache POI), ppt/ (PowerPoint authoring/rendering/export via Apache POI + LibreOffice), docx/ (Word document in-place editing via Apache POI XWPF), github/ (GitHub hosted remote MCP - repos, issues, PRs, Actions, code search), sql/ (dialect-agnostic SQL over Postgres/MySQL/SQLite/MSSQL, run on baseline node via a sha256-verified release-asset bundle), alma/ (ALMA per-tenant hosted remote MCP - read-only scorecards, indicators, regions, geo), ideogram/ (Ideogram official hosted remote MCP - per-user OAuth image generation, edit, reframe, upscale), strava/ (Strava REST API over a pinned npm package on stdio - per-user activities, segments, routes; personal scope only), resona-hub/ (Resona hosted remote MCP - private audio transcription, document OCR to Markdown and text postprocessing with a stored hub profile, org-bound bearer token), mslearn/ (Microsoft Learn hosted remote MCP - open, read-only official Microsoft/Azure docs search, code samples, page fetch), cloudflare-docs/ (Cloudflare hosted remote MCP - open, read-only Cloudflare developer docs search), huggingface/ (Hugging Face hosted remote MCP - open, read-only Hub models, datasets, Spaces, papers, docs; anonymous rate limits), hubspot/ (HubSpot official hosted remote MCP - per-user OAuth CRM records, activities, conversations, marketing analytics; org Owner registers the OAuth client first), slack/ (Slack official hosted remote MCP - per-user OAuth search, channel/thread history, canvases, lists, optional messaging; org Owner registers the OAuth client first)."
stage: alpha
---

# MCP Servers

Catalog entries for MCP servers that agents call for typed tool access to external systems. These are recipes, not implementations: the code and build for locally-run servers live in standalone repos; only the `MCP.md` catalog entry stays here. Not exclusive to any one Skaile domain.

Each server is a **single `MCP.md`**: the manifest frontmatter (transport, recipe, command, args, env) plus a body that carries the agent-facing guidance — when to reach for it, the typical tool flow, non-obvious gotchas, and any authoring rules. There is no separate `SKILL.md`; the per-tool "how" is carried by the server's own tool descriptions at connect time, and `MCP.md` carries the toolset-level "when + flow + gotchas" — unless the server sends those itself (see Conventions), in which case the body is just a source pointer and the tool list.

## Layout

```
mcp/                      <- MCP servers (one subfolder per server)
├── xls/               <- excel catalog entry (code: skaile-ai/excel-mcp)
│   └── MCP.md         <- catalog manifest + guidance for mcp:excel resolution
├── ppt/               <- ppt catalog entry (code: skaile-ai/powerpoint-mcp)
│   └── MCP.md         <- catalog manifest + guidance for mcp:ppt resolution
├── docx/              <- word catalog entry (code: skaile-ai/word-mcp)
│   └── MCP.md         <- catalog manifest + guidance for mcp:word resolution
├── github/            <- GitHub hosted remote MCP (no image - api.githubcopilot.com)
│   └── MCP.md         <- catalog manifest + guidance for mcp:github resolution (transport: http)
├── sql/               <- sql catalog entry (code: skaile-ai/sql-mcp)
│   └── MCP.md         <- catalog manifest + guidance for mcp:sql resolution (command: node + release payload)
├── alma/              <- ALMA per-tenant hosted remote MCP (no image - per-slug API host)
│   └── MCP.md         <- catalog manifest + guidance for mcp:alma resolution (transport: http, url per tenant)
├── ideogram/          <- Ideogram official hosted remote MCP (no image - per-user OAuth)
│   └── MCP.md         <- catalog manifest + guidance for mcp:ideogram resolution (transport: http, per-user OAuth)
├── strava/            <- Strava catalog entry (code: r-huijts/strava-mcp on npm)
│   └── MCP.md         <- catalog manifest + guidance for mcp:strava resolution (command: npx + pinned version)
├── resona-hub/        <- Resona hosted remote MCP (no image - code: ecsplico/resona)
│   └── MCP.md         <- catalog manifest + guidance for mcp:resona-hub resolution (transport: http, bearer auth block)
├── mslearn/           <- Microsoft Learn hosted remote MCP (no image - open, no credentials)
│   └── MCP.md         <- catalog manifest + guidance for mcp:mslearn resolution (transport: http, no auth)
├── cloudflare-docs/   <- Cloudflare docs hosted remote MCP (no image - open, no credentials)
│   └── MCP.md         <- catalog manifest + guidance for mcp:cloudflare-docs resolution (transport: http, no auth)
├── huggingface/       <- Hugging Face hosted remote MCP (no image - open, anonymous rate limits)
│   └── MCP.md         <- catalog manifest + guidance for mcp:huggingface resolution (transport: http, no auth)
├── hubspot/           <- HubSpot official hosted remote MCP (no image - per-user OAuth, org-registered client)
│   └── MCP.md         <- catalog manifest + guidance for mcp:hubspot resolution (transport: http, per-user OAuth)
└── slack/             <- Slack official hosted remote MCP (no image - per-user OAuth, org-registered client)
    └── MCP.md         <- catalog manifest + guidance for mcp:slack resolution (transport: http, per-user OAuth)
```

## Servers in this domain

| Server | Source | Stage | Purpose |
|---|---|---|---|
| [excel](xls/MCP.md) | `mcp/xls` | alpha (v0.18.0) | Excel (.xlsx/.xlsm/.xls) read/write via Apache POI, 79 tools over stdio — headless recalculation, cell styling & sheet presentation (write and read-back), conditional formatting (write and read-back), data validation, merged regions, cell notes and threaded comments, outline grouping, print setup, formula pattern search, line/bar charts, table row and column edits (incl. update by key and table diff), sheet and workbook protection, Power Query M read/write, password-encrypted workbooks, CSV/JSON Lines export and import, VBA export, per-workbook agent context, multi-call `batch`, queues to a real-Excel worker (`queue.*`, `remote.run`/`remote.job`: macros, Power Query and pivot refresh, real recalculation, `.xlsb` conversion), a read-only stream mode for workbooks too large to load, plus a review path (`workbook.audit`, `cell.trace`). |
| [ppt](ppt/MCP.md) | `mcp/ppt` | stable (v1.2.1) | PowerPoint (.pptx/.pptm) authoring, rendering, export via Apache POI + LibreOffice, 52 tools over stdio. |
| [word](docx/MCP.md) | `mcp/docx` | stable (v0.10.0) | Word (.docx) source-free creation, Template composition, and in-place editing via Apache POI XWPF — a neutral blank baseline plus Block-addressed body/header/footer/text-box flows, Named styles, tables, PDF previews, properties/fields, image/media writes, and Revision/Comment collaboration, including a one-call original-vs-proposed review of a marked-up document (`revision.diff`); 40 tools over stdio. |
| [github](github/MCP.md) | `mcp/github` | alpha (v0.1.1) | GitHub hosted remote MCP (api.githubcopilot.com) over streamable HTTP - repos, issues, PRs, Actions, code search; permission-scoped to the connected GitHub identity. |
| [sql](sql/MCP.md) | `mcp/sql` | alpha (v0.2.0) | Dialect-agnostic SQL over Postgres/MySQL/SQLite/MSSQL, permission-scoped, stdio. Bundle shipped as a sha256-verified GitHub release asset, run on baseline `node` (first `command: node` entry). |
| [alma](alma/MCP.md) | `mcp/alma` | alpha (v1.0.0) | ALMA per-tenant hosted remote MCP over streamable HTTP - read-only scorecards, indicators, regions, period maps, time series, geo; permission- and region-scoped to a PAT. URL is per-slug; auth is a static PAT bound per-org at the platform. |
| [ideogram](ideogram/MCP.md) | `mcp/ideogram` | alpha (v0.1.0) | Ideogram official hosted remote MCP over streamable HTTP - generate (incl. typography), edit/inpaint, reframe/outpaint, upscale. Per-user OAuth: each user signs in to their own Ideogram account and draws on their own subscription credits. (Central org-key route is the `use-ideogram-image` skill in `use/`.) |
| [strava](strava/MCP.md) | `mcp/strava` | alpha (v0.1.0) | Strava REST API (`api/v3`) over stdio - activities, laps, streams, athlete profile/stats/zones, segments, routes, GPX/TCX export; 25 tools. Runs the third-party `@r-huijts/strava-mcp-server` npm package at a pinned version (first `command: npx` entry). Deliberately **not** Strava's hosted MCP, which refuses our egress IP range. Per-user credentials; **personal scope only** (Strava's API terms allow an athlete's data to be shown to that athlete alone). |
| [resona-hub](resona-hub/MCP.md) | `mcp/resona-hub` | alpha (v0.2.2) | Resona hosted remote MCP over Streamable HTTP - private audio transcription, document OCR to Markdown and postprocessing of text with a stored hub profile, as asynchronous jobs on the organization's approved workers; 10 tools. Auth is an org-bound Resona client token declared as a bearer `auth` block (instance secret), so the hub scopes every job to that organization. |
| [mslearn](mslearn/MCP.md) | `mcp/mslearn` | alpha (v0.1.0) | Microsoft Learn hosted remote MCP (learn.microsoft.com/api/mcp) over streamable HTTP - search official Microsoft/Azure docs, search code samples, fetch a Learn page as Markdown; 3 read-only tools. Open server: no credentials, no `auth` block, safe for any job description. |
| [cloudflare-docs](cloudflare-docs/MCP.md) | `mcp/cloudflare-docs` | alpha (v0.1.0) | Cloudflare documentation hosted remote MCP (docs.mcp.cloudflare.com/mcp) over streamable HTTP - search the Cloudflare developer docs, Pages-to-Workers migration guide; 2 read-only tools, no account access. Open server: no credentials, no `auth` block, safe for any job description. |
| [huggingface](huggingface/MCP.md) | `mcp/huggingface` | alpha (v0.1.0) | Hugging Face hosted remote MCP (huggingface.co/mcp) over streamable HTTP - search and inspect Hub models, datasets, Spaces, papers and docs via `hf_fs`, `hub_repo_search`, `hub_repo_details`; 4 read-only tools anonymously. Open server: no credentials, no `auth` block; anonymous use is rate-limited (an optional HF token would raise limits, deliberately not bound). |
| [hubspot](hubspot/MCP.md) | `mcp/hubspot` | alpha (v0.1.0) | HubSpot official hosted remote MCP (mcp.hubspot.com) over streamable HTTP - search, fetch and SQL-query CRM records, activities, conversations, campaign/email/content analytics, and confirmed CRM and marketing writes. Per-user OAuth with PKCE through the organization's own HubSpot MCP connector: no dynamic client registration, so an organization Owner registers the client under Organization settings → Providers → OAuth clients for MCP servers first. No `auth` block. |
| [slack](slack/MCP.md) | `mcp/slack` | alpha (v0.1.0) | Slack official hosted remote MCP (mcp.slack.com/mcp) over streamable HTTP - search messages, files, channels and users, read channel/thread history, canvases, lists, profiles; send/schedule messages, reactions, channel/canvas/list creation and uploads only with write scopes. Per-user OAuth (user token) through the organization's own internal Slack app with the MCP feature on: no dynamic client registration, so an organization Owner registers the client and its user scopes under Organization settings → Providers → OAuth clients for MCP servers first. No `auth` block. |

## Conventions

- Each MCP server has a single `MCP.md` carrying both the default runtime config (transport, command, args, env) — so users can add `mcp:<name>` to skaile.yaml dependencies — and the agent-facing guidance in its body.
- **A server whose `initialize` instructions we control may carry its guidance itself.** The platform pastes the whole body into the prompt on every turn, so a server we build (or whose source we own, like `ecsplico/resona` behind `resona-hub/`) should send its "when + flow + gotchas" as its MCP `initialize` instructions instead: every client surfaces those, and they always match the running server. Its body then shrinks to a source pointer and the tool enumeration. `mcp/xls/MCP.md` does this from excel-mcp 0.9.0 (31k characters of body down to 2.6k), and `mcp/docx/MCP.md` from word-mcp 0.8.0. Third-party servers keep their guidance in the body, since we cannot change what they send.
- Implementation docs (plans, deferral logs, engineering notes) live with the code in the standalone MCP repos; `MCP.md` here links to them rather than duplicating content.
- Locally-run services are self-contained (own Dockerfile, own dependency graph) and expose self-describe tools so agents can branch on feature flags without hard-coding server versions. Their **code and build live in standalone repos** (`xls` -> `skaile-ai/excel-mcp`, `ppt` -> `skaile-ai/powerpoint-mcp`, `docx` -> `skaile-ai/word-mcp`); only the `MCP.md` catalog entry stays here, and the platform Nix flake (`mcps.*`) sources the build from those repos. Hosted remote servers (e.g. `github/`) ship no image - their `MCP.md` declares the endpoint (`transport: http` + `url`), and auth is bound per-org at the platform layer. A remote entry may also declare the credential *shape* in an `auth` block (see Authentication declarations below) while the value stays a per-org instance secret; `resona-hub/` is the first such entry.
- Paths in tool arguments are sandboxed to the server's data root env var. Host paths must be translated to container-local paths by the agent before tool invocation. (Remote servers have no local path sandbox - they are scoped by the connected identity's permissions instead.)
- **Release-asset (`command: node`) servers.** A pure-JS server may ship its bundle as a public GitHub **release** asset instead of a Nix recipe or a remote endpoint. Its `MCP.md` declares `command: node`, `args: ["${workspace}/.skaile/assets/mcp-server/<name>/server.js"]`, and a `payload: { url, sha256, dest }` block. At session materialization the platform fetches the payload (https + GitHub host-allowlist), **verifies the sha256**, and writes it next to `MCP.md`; the runner substitutes `${workspace}` → the session workspace root. The bundle must be **publicly** fetchable (the catalog fetch path is unauthenticated) even when the source repo is private. `sql/` is the first such entry; bump `version` + `payload.url` + `payload.sha256` together on each release.
- **npm-based (`command: npx`) servers.** A third-party server published only to npm, with no release-asset bundle to hash, may be declared as `command: npx`, `args: ["-y", "<pkg>@<exact-version>"]`. Unlike the release-asset shape there is **no integrity verification**: `npx` re-resolves the package from the registry on every session start. The version must therefore be pinned exactly — that stops a new upstream release from silently entering customer containers, but it does not protect against a republished tag or a compromised registry account, so prefer a sha256-verified release asset whenever the upstream offers one. `strava/` is the first such entry; bump `version` and the pin in `args` together.
- Versioning: each locally-built MCP carries its own version in source (`pom.xml`, in its standalone repo) and mirrors it into the `MCP.md` `version` here (synced on release via the `mcp-release` dispatch, or bump manually). The catalog `version` may run ahead of the release by a patch when only the `MCP.md` changes (ppt 1.2.1 carries `lazy: true` over jar v1.2.0; word 0.9.1 did the same over v0.9.0 until word-mcp 0.10.0): the store publishes only versions it has never published, so a catalog-only change needs a new number. The next release must then be greater than the catalog version: `mcp-release-bump.yml` fails on a lower one, and on an equal one it warns and leaves the marker as it is. Remote servers with no source build (e.g. `github/`) carry their version directly in `MCP.md` frontmatter. A remote server whose source repo cuts releases may opt into the same dispatch instead: it carries the `# mcp-catalog-version` marker and a `case` in `mcp-release-bump.yml`, and its version follows the server release (`resona-hub` follows the `ecsplico/resona` hub release, not a `pom.xml`).
- **Catalog entries describe the released version.** An `MCP.md` body describes the release its `version:` names (or, for a catalog-only patch, the release it sits on) — not the server's `main`. The platform flake pins each locally-built MCP to a release tag, so every body claim (tool inventory, per-category counts, Limitations, `Known issues in <version>` headings) belongs to that release. Describing unreleased work would tell an agent about tools the jar in its session does not have — a wrong document, not merely a stale one.
- **Bump-PR review duties.** The `mcp-release` dispatch rewrites only the `version:` marker line; it touches nothing in the body. Tool counts, per-category counts, `Known issues in <version>` headings and any Limitation the new release invalidates must be re-derived from that release's README tool table before the bump PR merges — as must the server's row in the table above. The workflow attaches a generated checklist of every version-sensitive line it found and opens the PR as a **draft**, so a bump cannot be waved through while the prose still describes the previous release; clear the draft once it matches.
- **Declaring an enumeration for the parity check.** An entry may wrap an enumeration whose backticked names are the server's **wire** names — `workbook.open`, not a prose paraphrase — in a `<!-- mcp-catalog-tools -->` / `<!-- /mcp-catalog-tools -->` pair. Both markers are required: the block's extent is declared, never inferred from the next heading, because the prose below an enumeration names tools in passing and a stray mention of a tool the release **dropped** would satisfy the diff and hide the removal. Declaring it opts that entry into a mechanical, name-level diff against the `tools` array the `mcp-release` dispatch carries — which is all this repo ever sees; how the sender builds that array is its own business — and the bump PR body then lists exactly which tools the release added and which it dropped. The marker is an opt-in and not a heuristic: an entry that omits names for whole categories, or writes them in a form the wire does not use, would diff to dozens of differences that are not there — so an entry without the marker is reported as **not checked** rather than guessed at, and that wording is deliberate, because "not checked" and "checked, nothing changed" must never read the same. Eagerness stays prose: the check prints the release's eager tools beside a pointer to the paragraph that claims them, for a human to compare, and asserts nothing about it. `mcp/xls/MCP.md` is the first entry to declare the marker.

## Authentication declarations (the `auth` block)

The platform's per-instance secret capability ("Bring Your Own Key") lets an org
admin (or a project/session owner) paste a static credential for an asset; the
platform stores it **encrypted** and injects it into the session at materialization.
An asset opts in by declaring the auth **shape** in its manifest frontmatter - the
manifest **never** contains the secret value, only a description of what to collect
and how to inject it:

```yaml
auth:
  type: api-key            # api-key | bearer | basic
  inject: env              # header | env
  env: IDEOGRAM_API_KEY    # (inject: env)    the variable name the secret is provisioned as
  header: Api-Key          # (inject: header) the request header the secret is written to
  fields:
    - { key: apiKey, label: "Ideogram API key", secret: true }
```

- `type` - the credential kind the UI collects (`api-key`, `bearer`, `basic`). With
  `inject: header` it also decides the header value: `bearer` writes
  `<header>: Bearer <secret>`, `api-key` writes the raw secret with no scheme prefix,
  `basic` writes HTTP Basic credentials (the platform maps these to the instance's
  `authScheme` `bearer` / `raw` / `basic`).
- `inject` - where the platform places the resolved secret:
  - `env` - provisioned as an **environment variable** named by `env:`; this is how a
    **skill** receives a key (e.g. the `use-ideogram-image` skill reads
    `$IDEOGRAM_API_KEY`).
  - `header` - written into a request **header** named by `header:`; this is how a
    **keyed remote MCP** (the `alma`-style static-PAT shape) receives a credential
    without baking it into the catalog entry.
- `fields` - what the configure-instance UI prompts for; mark secrets `secret: true`
  so they are masked and stored encrypted.

When **not** to declare an `auth` block: remote MCPs whose auth is handled by the
platform's OAuth path carry **no** `auth` block at all - `github/` (per-user GitHub
OAuth) and `ideogram/` (per-user Ideogram OAuth) leave auth entirely to the platform.
So do `hubspot/` and `slack/`, whose servers offer no dynamic client registration:
there the platform signs users in through an OAuth client an organization Owner
registered once (Organization settings → Providers → OAuth clients for MCP servers),
still without an `auth` block in the manifest.
Use an `auth` block only for the static-key / paste-a-credential routes. Open remote
MCPs that need no credentials at all (`mslearn/`, `cloudflare-docs/`,
`huggingface/`) carry neither an `auth` block nor any platform OAuth binding.
