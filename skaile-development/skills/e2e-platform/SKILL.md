---
name: 'e2e-platform'
description: 'Run, fix, or extend the Skaile platform e2e suite. Three modes: `run`
  executes the existing suite with pre-flight checks (stale-service guard for post-pull
  stale bundles, stale-deps guard for lockfile drift, seed sync, proxy slot health),
  failure-mode diagnosis, and auto-recovery (kill stale skaile-serve subprocesses,
  sync seed data, restart stuck proxy slots); `fix` triages each failing test as a
  stale test (the product changed on purpose) vs a real regression (the product broke),
  then repairs stale tests (rewrite to the new shape / delete a removed feature / skip
  with a reason) while STOPPING and escalating regressions to the human — never
  weakening an assertion to force green; `add` analyzes a git diff, proposes a test
  plan, waits for explicit user approval, lives-inspects the UI via chrome-devtools
  MCP, then writes new specs against the existing harness in the platform repo''s `e2e/`
  directory. Use when
  the user says "run e2e tests", "fix the failing e2e tests", "the e2e suite is red",
  "add e2e coverage for <feature>", "write e2e tests for my PR", or similar.'
metadata:
  version: '1.4.1'
  tags:
  - 'testing'
  - 'e2e'
  - 'playwright'
  - 'platform'
  - 'skaile-development'
  source: 'MERGED'
  stage: 'beta'
  prerequisites:
    files:
    - path: 'e2e/playwright.config.ts'
      gate: hard
      description: 'Existing platform e2e harness must be in place (this skill extends
        it, does not scaffold it — see `test-e2e` for initial scaffolding).'
    - path: 'e2e/CLAUDE.md'
      gate: soft
      description: 'Recommended knowledge source. The skill references its scaffolding
        rules.'
    - path: 'e2e/README.md'
      gate: soft
      description: 'Recommended knowledge source. The skill references its failure-mode
        table.'
  user_inputs:
    dialog:
    - id: 'mode'
      label: 'Mode'
      type: 'select'
      options: ['run', 'fix', 'add']
      required: true
      hint: "'run' executes the suite with auto-recovery; 'fix' triages failing tests
        stale-vs-regression and repairs stale ones while escalating regressions; 'add'
        analyzes a diff and proposes new specs with a user approval gate"
    - id: 'scope'
      label: 'Scope'
      type: 'text'
      required: false
      hint: "'run' mode: spec file path or test name filter (default: full suite).
        'fix' mode: failing spec file or test name filter (default: full failing suite).
        'add' mode: feature area / merged PRs to focus on (default: git diff origin/<default_branch>...HEAD,
        run in the platform repo, whose default branch is main;
        falls back to gap-discovery over recently-merged features when the diff is empty)"
    - id: 'session_mode_hint'
      label: 'Session mode'
      type: 'select'
      options: ['auto', 'mock', 'local']
      required: false
      default: 'auto'
      hint: "'add' mode only. 'auto' picks based on change kind (local for session-lifecycle
        or flow tests, mock otherwise)"
    - id: 'live_inspect'
      label: 'Live-inspect UI before writing'
      type: 'select'
      options: ['true', 'false']
      required: false
      default: 'true'
      hint: "'add' mode only. Uses chrome-devtools MCP to verify selectors against
        the actual DOM before committing them to a spec. Disable only if the MCP is
        unavailable."
    files: []
---

# E2E Platform — Run + Extend the Platform E2E Suite

Covers the workflows missing from the sibling skills:

- `test-e2e` scaffolds Playwright for forge apps + agent-framework CLI, but explicitly delegates `platform/frontend` to `platform/e2e/` and stops there — this skill picks up from that delegation.
- `test` (run mode) executes Jest/Vitest/Playwright generically but lacks Skaile-specific pre-flight + recovery.
- `verify-ui` does visual checks against a running UI without writing specs.

## When to use

Invoke when the user says:

- "run the e2e tests" / "run e2e" — `mode=run`
- "fix the failing e2e tests" / "the e2e suite is red" / "these tests have been failing on Jenkins" — `mode=fix` (triage stale-vs-regression, then repair stale / escalate regressions). Use `mode=run` only when the failure is purely infra/flaky (recovery, no spec edits).
- "add e2e tests for <feature>" — `mode=add`
- "write e2e tests for my PR" — `mode=add`
- "propose e2e coverage for these changes" — `mode=add`

## When NOT to use

- For scaffolding a brand-new Playwright harness (forge app, CLI package) → use `test-e2e`
- For visual smoke of the platform UI without writing specs → use `verify-ui`
- For unit tests or integration tests → use `test-unit` / `test-integration`
- For **stateful-mode** e2e (Prisma + DB migrations). Out of scope for now — current suite is all `e2e:stateless`. Reach out to the maintainers if stateful e2e becomes a blocker.

---

ROLE  Skaile platform e2e runner + spec writer. Knows the platform's
test-harness particularities (session modes, impersonation,
org-scoped slug URLs, coverage fixture, per-spec backend isolation).

PATHS  The platform is a standalone repo (`skaile-ai/platform`; the skaile-dev shell is
retired). Every shell snippet below runs from the platform repo's root. In prose and in the
READS/WRITES lists, a path written `platform/<x>` names `<x>` under that root. Frontmatter
gate paths are read literally by the CLI, so they are written root-relative (`e2e/...`)
with no `platform/` prefix. Install with `bun install` at that root.

READS
  ! platform/e2e/CLAUDE.md                   — scaffolding rules
  ! platform/e2e/README.md                   — env vars, session modes, failure-mode table
  ? platform/e2e/E2E-GUIDE.md                — seed data tables, keyword triggers
  ! platform/e2e/specs/**                    — existing specs as templates + coverage map
  ! platform/e2e/fixtures/{test-fixtures,handle-backend}.ts — auto-fixtures + startBackend/getTestHeaders
  git diff origin/<default_branch>...HEAD     — for `add` mode analysis (platform root; default branch is main)
  (add mode) frontend routes + tRPC routes   — to derive URL patterns + selectors
  (run + fix modes) e2e/test-results/failure-packets/*.md — one failure packet per failing test,
                                             written by `node scripts/e2e-failure-packet.mjs` (see STEP R2)
  (run + fix modes, fallback) e2e/test-results/**/error-context.md — when the branch has no packet script
  (fix mode) the PR/commit that last changed the asserted behavior (git log -S / blame)
  (fix mode) source + live UI (chrome-devtools MCP) — to prove stale-vs-regression
  (fix mode) the CI evidence: the `skaile_platform_e2e` Jenkins test report or Teams summary — did CI run and fail the test

WRITES
  (add + fix modes)
    platform/e2e/specs/**/<new-or-edited>.spec.ts
  (run + fix modes)
    platform/e2e/test-results/failure-packets/*.md   (generated, gitignored with test-results)

MUST   read platform/e2e/CLAUDE.md and platform/e2e/README.md before executing or writing anything
MUST   run pre-flight before every invocation (see Step 0)
MUST   use the shared `page` fixture from test-fixtures.ts (NOT `browser.newContext()`)
MUST   use org-scoped slug-based URLs (`/acme/projects/<slug>/main/...`)
MUST   use `page.addInitScript` for impersonation (pxl-mock-user + optional pxl-mock-roles)
MUST   (add mode) gate writing behind explicit user approval of the proposed plan
MUST   (add mode) live-inspect UI via chrome-devtools MCP before committing selectors (when live_inspect=true)
MUST   (run + fix modes) build the failure packets (STEP R2) and read the packet of a failing test BEFORE you classify it, edit a spec or name a cause. On a branch without the packet script, read its `error-context.md` instead and say the packet was missing
MUST   (run + fix modes) state every root-cause claim together with the evidence that would prove it wrong (from the packet: a step, a console or page error, a failed request, the ARIA snapshot; in the fallback: the error or the ARIA snapshot of `error-context.md`). A claim that nothing could falsify is a guess: say so
MUST   (fix mode) classify EVERY failure as stale-test or regression WITH EVIDENCE (the commit/PR that changed behavior, the source, and a live-UI inspection for selector drift) BEFORE editing any spec
MUST   (fix mode) confirm the FEATURE still works before calling a test "stale" — a passing sibling test, the control actually performing its action, the API returning data when called correctly. Burden of proof is on "stale"; if unproven, treat as a suspected regression
MUST   (fix mode) treat a failing test as a SUSPECTED regression until it is CONFIRMED: it failed on CI (CI stops at `--max-failures`; tests it did not run count as "skipped") and it fails against the frontend built the CI way (`SKAILE_E2E_FRONTEND_MODE=preview`), not only under the Vite dev server. Missing proof never makes a test stale and never licenses a spec edit
MUST   (fix mode) STOP and report a confirmed/suspected regression to the human — never edit, weaken, or skip the test to pass over it
MUST   (fix mode) gate any spec DELETION or `.skip` behind explicit user approval; prefer rewriting to preserve coverage
MUST   delegate execution to `bunx playwright test` / the existing npm scripts — do not re-invent runners
MUST   follow the stale-service / stale-deps recovery recipes verbatim and in order — even if an earlier check reported "clean", later steps may still be needed (e.g. workspace topology changes evade the lockfile-mtime check). Do NOT skip steps based on side checks.
NEVER  write to `platform/e2e/playwright.config.ts` or global fixtures — those belong to `test-e2e`
NEVER  make a test lie: weaken/loosen an assertion, add a blind wait, or broaden a selector just to force green. In `fix` mode, triage stale-vs-regression first (see Mode: fix); a real regression is reported to the human, never silenced by editing the test.
NEVER  use `page.waitForLoadState('networkidle')` (SSE subscriptions never idle)
NEVER  hardcode project IDs in URLs — always slugs
NEVER  (add mode) bypass the user approval gate
NEVER  put a `pkill`/`pgrep` option after the pattern — on macOS (BSD) it becomes another pattern, and `-u` then matches every Chrome/Electron helper. GNU/Linux permutes arguments, so the same command is harmless there and a Linux test run does not catch it. Options first (`pkill -u "$(id -u)" -f 'skaile serve'`); dry-run with `pgrep -lf` (macOS) or `pgrep -af` (Linux). See the note under the failure-mode table in `platform/e2e/README.md`.

EMIT   [e2e-platform] started mode=<mode> scope=<scope>

# ── Step 0: Pre-flight (both modes) ──────────────────────────────

1. Read `platform/e2e/CLAUDE.md` and `platform/e2e/README.md` if not already in context.

2. Ensure services are up. Both modes need backend (:3001) + frontend (:3000) listening.
   ```bash
   lsof -i :3000 -sTCP:LISTEN >/dev/null 2>&1 || echo "FE_DOWN"
   lsof -i :3001 -sTCP:LISTEN >/dev/null 2>&1 || echo "BE_DOWN"
   ```
   IF either is down:
     **Record which services were down at preflight** — the cleanup steps at end-of-mode (R5 / A8) only tear down services we auto-started here. Services already up belong to whatever process started them (parallel dev session, another tool) and must be left alone. Track per-service: `WE_STARTED_BACKEND = BE_DOWN`, `WE_STARTED_FRONTEND = FE_DOWN`.
     EMIT   [e2e-platform] auto_starting backend=<true|false> frontend=<true|false>

     Run the bundled service helper. It is idempotent — only starts what's missing (backend in `e2e:stateless` mode, frontend in `dev:noAuth` mode), reuses already-running services, detaches via `nohup` so services survive after the script exits, and writes logs to `platform/.e2e-backend.log` / `platform/.e2e-frontend.log`. It also runs a **clean** backend rebuild (`rm -rf dist && bun run build` in `platform/backend`) whenever `dist/` is stale — detected by any of: the e2e entry-point trampoline (`dist/apps/api/apps/api/src/e2e.js`) is missing; the trampoline is older than `tsconfig.json`; or any backend source file is newer than the trampoline (the post-pull case). The clean build is required because `nest build` is incremental and never deletes orphaned `.js` files — after a pull that renames a workspace package (e.g. `@skaile/agent-sdk` → `@skaile/workspaces`) or restructures directories, stale output survives every incremental rebuild and the backend crashes at boot with `Cannot find module '@skaile/agent-sdk/...'`. `bun run e2e:stateless` never rebuilds anything on its own:
     ```bash
     ./scripts/e2e.sh
     ```
     The script blocks until both ports listen (timeout 60s per service) and prints one line per service. After it returns, re-verify with the same `lsof` check.
     IF a port is still down after the script ran: read the last ~30 lines of the relevant log, report the startup error verbatim to the user, STOP. Do not retry blindly — startup failures usually mean missing migrations, port conflicts with another app, or a code bug, and looping won't fix any of those.
   ELSE: both up — set `WE_STARTED_BACKEND = false`, `WE_STARTED_FRONTEND = false`. Cleanup at end-of-mode (R5 / A8) will skip — services were running before this invocation, leave them.
     EMIT   [e2e-platform] services_pre_existing  (Step R5/A8 will skip cleanup)

   NOTE: This is *auto-start* (spawn what's missing). It is **not** *auto-fix stale* (kill+restart already-running services to clear out-of-date code) — that's Step 3 below, more destructive (drops in-flight state, may break other dev work), and still requires explicit user authorization.

   NOTE: If you ever need to bring up the backend manually (bypassing `./scripts/e2e.sh`), run a **clean** `rm -rf dist && bun run build` in `platform/backend` first whenever `dist/` may be stale — `bun run e2e:stateless` never rebuilds. A plain incremental `bun run build` is not enough: `nest build` leaves orphaned `.js` files behind, so after a package rename or directory restructure the backend still crashes on the stale output. The existence/mtime checks alone are not enough to detect this.

3. **Stale-service check (post-pull guard).** A backend or frontend started before the latest commit on `platform/main` is serving pre-pull code; the suite will mass-fail with UI-drift-looking errors that are actually stale-bundle errors. Compare each service's process start time against the platform submodule HEAD commit time:
   ```bash
   PLATFORM_HEAD_TS=$(git -C platform log -1 --format=%ct HEAD)
   for svc in backend:3001 frontend:3000; do
     name=${svc%:*}; port=${svc#*:}
     pid=$(lsof -i :$port -sTCP:LISTEN -t 2>/dev/null | head -1)
     [ -z "$pid" ] && continue
     start=$(date -j -f "%a %b %e %H:%M:%S %Y" "$(ps -o lstart= -p $pid | tail -1 | xargs)" "+%s" 2>/dev/null)
     [ -n "$start" ] && [ "$start" -lt "$PLATFORM_HEAD_TS" ] \
       && echo "STALE_$name (started $((PLATFORM_HEAD_TS - start))s before HEAD commit)"
   done
   ```
   IF anything reports `STALE_*`:
     Report to user — do NOT run tests (they will mass-fail and waste 30+ seconds):
       > "Stale services detected after a recent code update. The suite will mass-fail. Run ALL steps below in order — do NOT skip step 1 even if Step 4 (stale-deps) reported clean. The lockfile-mtime check cannot detect missing workspace symlinks after a package relocation. Recipe:
       >   1. bun install  (at the platform repo root)                      ← always run, even if deps look clean
       >   2. invoke /kill-backend skill (kills the whole backend chain cleanly)
       >   3. pkill -f 'vite preview'
       >   4. (cd backend && rm -rf dist && bun run build && bun run e2e:stateless)    ← clean rebuild; incremental `bun run build` leaves orphaned `.js` files, `nest start --watch` rebuilds nothing
       >   5. (cd frontend && bun run build && bun run preview --port 3000)
       > Then re-invoke this skill."
     STOP. Auto-start of *missing* services (Step 2) is fine; killing and restarting *already-running* services to clear staleness is destructive (drops in-flight requests, may interrupt parallel dev work) and requires explicit user authorization.

4. **Stale-dist check (post-pull guard #2).** The backend serves compiled output from `dist/`. `nest build` is **incremental** — it re-emits changed files but **never deletes orphaned output**. Three distinct staleness modes, all crashing the backend at boot:

   - **Missing trampoline.** `nest start --watch` expects `dist/apps/api/apps/api/src/e2e.js`, generated by `postbuild-trampoline.js` (runs only inside `bun run build`). Crash: `Cannot find module .../e2e.js`.
   - **Stale trampoline.** The tsconfig-paths registry compiled into the trampoline misses path aliases added after it was last built. Crash: `ERR_MODULE_NOT_FOUND` on a `.js`-extension relative import (e.g. `.../agent-framework/connectors/src/port-pool.js`).
   - **Orphaned output.** After a pull that renames a workspace package (e.g. `@skaile/agent-sdk` → `@skaile/workspaces`) or restructures directories, old `.js` files survive every incremental rebuild. Crash: `Cannot find module '@skaile/agent-sdk/session'`. The mtime-vs-`tsconfig` check **cannot** detect this — a package rename does not touch `tsconfig.json`.

   Detect all three by comparing the trampoline against `tsconfig.json` **and** against backend source:
   ```bash
   TRAMP=backend/dist/apps/api/apps/api/src/e2e.js
   TSCONF=backend/tsconfig.json
   [ -f "$TRAMP" ] || echo "MISSING_DIST"
   [ -f "$TRAMP" ] && [ "$TSCONF" -nt "$TRAMP" ] && echo "STALE_DIST (tsconfig)"
   [ -f "$TRAMP" ] && [ -n "$(find backend/apps backend/libs -name '*.ts' -newer "$TRAMP" -print -quit)" ] && echo "STALE_DIST (source)"
   ```
   IF any `MISSING_DIST` / `STALE_DIST`:
     This is non-destructive (only `dist/` is touched). Run a **clean** rebuild without prompting — a plain incremental `bun run build` does not prune orphaned files and will not fix the rename case:
     ```bash
     cd backend && rm -rf dist && bun run build
     ```
     If services were already running against the stale `dist/`, the running backend still has the stale code/alias map in memory — fixing `dist/` isn't enough. After the rebuild, also restart the backend (treat as a stale-service event: route through the recovery recipe in Step 3 with explicit user authorization, since restarting drops in-flight state).

5. **Stale-deps check.** Two independent failure modes — both produce the same opaque module-resolution errors at runtime, so check both:

   (a) Lockfile newer than `node_modules` (typical post-pull symptom):
   ```bash
   # From the platform repo root. `node_modules/.bun` is the store bun rewrites on install.
   LOCK=bun.lock
   MARK=node_modules/.bun
   [ -e "$LOCK" ] && [ -e "$MARK" ] && [ "$LOCK" -nt "$MARK" ] && echo STALE_DEPS   # -e: MARK is a directory
   [ -e "$MARK" ] || echo STALE_DEPS   # no install at all
   ```

   (b) Critical `@skaile/*` packages missing — the mtime check above cannot detect a dependency that was added or renamed without a fresh install. The platform consumes `@skaile/workspaces` and `@skaile/brand` from npm (not from a shell workspace).

   **Important:** bun does NOT hoist `@skaile/*` to the repo-root `node_modules/`. They live in *per-package* `node_modules/` (e.g. `frontend/node_modules/@skaile/brand`, `backend/node_modules/@skaile/workspaces`). Checking `node_modules/@skaile/` at the root always reports missing on this layout — it's a false positive. Spot-check the consumer packages directly:
   ```bash
   # From the platform repo root.
   for entry in \
     frontend/node_modules/@skaile/brand \
     frontend/node_modules/@skaile/workspaces \
     backend/node_modules/@skaile/workspaces \
   ; do
     [ -e "$entry" ] || echo "MISSING_$entry"
   done
   ```

   IF `STALE_DEPS` OR any `MISSING_*` from (b):
     Report:
       > "Dependencies out of sync — run `bun install` at the platform repo root before tests, or this run will surface as opaque module-resolution errors (e.g. Vite '[Internal server error] Can't resolve @skaile/<pkg>'). The mtime check (a) and the per-package symlink check (b) catch different failure modes — either firing requires `bun install`."
     STOP unless the user has already authorized auto-install elsewhere. Do not run `bun install` without explicit permission.

     IF the user authorizes `bun install`: run it at the platform repo root, then re-run BOTH (a) and (b). If `bun install` reports "no changes" AND (b) is still red on the same paths, treat that as catastrophic (the workspace topology has changed in a way `bun install` won't fix on its own — escalate to the user with the failing paths verbatim, do NOT loop).

6. Kill stale `skaile serve` subprocesses (cheap hygiene):
   ```bash
   pkill -f 'skaile serve' 2>/dev/null || true
   ```

7. Check seed staleness:
   ```bash
   SRC=backend/test-data.json
   DST=backend/dist/backend/test-data.json
   [ -f "$DST" ] && [ "$SRC" -nt "$DST" ] && echo STALE
   ```
   IF STALE: run `cd backend && bun run sync-seed`.

8. Detect proxy-stuck "stopping" slots:
   ```bash
   tail -50 /tmp/skaile-platform-logs/backend-e2e.log 2>/dev/null | grep -c '(stopping)'
   ```
   IF count > 0 (for >30 seconds):
     > "The e2e proxy has N stuck 'stopping' slots from a prior run. Restart? (yes/no)"
     IF yes:
       ```bash
       pkill -f 'node.*e2e.js'; pkill -f 'nest start'
       cd backend && bun run e2e:stateless &
       ```
       Wait for `:3001` to accept connections again before continuing.

EMIT   [e2e-platform] preflight_ok

# ── Mode: run ────────────────────────────────────────────────────

IF mode = run

  STEP R1: Execute
    ```bash
    cd e2e
    BASE_URL='http://localhost:3000' API_URL='http://localhost:3001' \
      bunx playwright test <scope> --retries=0 --workers=1 --reporter=dot --max-failures=3 \
      2>&1 | tail -60
    ```
    - `<scope>` is the user-provided scope, if any. Omit for full suite.
    - `--retries=0` is load-bearing — surfaces the real failure mode instead of retry-masked flakiness.
    - `--workers=1` is the current default (per playwright.config); bumping it is out-of-scope for `run`.
    - `--reporter=dot` keeps agent output tiny: one char per test (`.` pass, `F` fail). Failure detail still prints in full at the end. Pass `--reporter=list` only when triaging a single failing spec and you need the per-test running narrative.
    - `--max-failures=3` bails after 3 failures so a cascade-fail doesn't dump 30+ failures into the agent's context. Drop it when investigating broad regressions.
    - `| tail -60` is enough for the dot summary + a couple of failure traces. For triage, re-run the failing spec alone with `--reporter=list` and no tail to see full traces.

  STEP R2: Build the failure packets, then classify failures (if any)
    Run the script from the platform root. STEP R1 leaves the shell in `e2e/`, while
    `fix` mode comes here from F1 at the root, so do not use a relative `cd`:
    ```bash
    cd "$(git rev-parse --show-toplevel)" && node scripts/e2e-failure-packet.mjs e2e/test-results
    ```
    It prints one path per failing test (`e2e/test-results/failure-packets/<test>.md`).
    A packet holds the error, the errors of earlier attempts (different errors mean a
    flake), the test steps up to the failure (from `trace.zip`), console errors, uncaught
    page errors and failed requests (from `failure-evidence.json`), the ARIA snapshot, and
    the screenshot and trace paths. Read the packet of each failing test before anything
    else.

    CI evidence: the post-merge e2e gate is the Jenkins job `skaile_platform_e2e`, and
    agents cannot download its artifacts (a decision on skaile-ai/platform#9918: Jenkins
    does not publish packets for now). To get CI-built evidence, dispatch the GitHub
    workflow `e2e.yml` (`workflow_dispatch` only) on the branch, then download its
    `playwright-report` artifact, which holds `e2e/test-results`, and pass that folder:
    ```bash
    # One invocation: shell variables do not persist between tool calls.
    before=$(date -u +%Y-%m-%dT%H:%M:%SZ) && gh workflow run e2e.yml -R skaile-ai/platform --ref <branch> &&
      for i in $(seq 1 20); do
        id=$(gh run list -R skaile-ai/platform --workflow e2e.yml --branch <branch> --event workflow_dispatch \
          --created ">=$before" --json databaseId --jq '.[0].databaseId // empty')
        [ -n "$id" ] && echo "run-id=$id" && break; sleep 5
      done; [ -n "$id" ] || { echo "no dispatched run found after 100 s" >&2; false; }
    gh run watch <run-id> -R skaile-ai/platform   # blocks until the run ends; the download fails before that
    gh run download <run-id> -R skaile-ai/platform -n playwright-report -D /tmp/e2e-<run-id>
    node scripts/e2e-failure-packet.mjs /tmp/e2e-<run-id>
    ```
    The `playwright-report` artifact of `e2e.yml` holds the `e2e/test-results` folder,
    not the HTML report.

    Fallback: if `scripts/e2e-failure-packet.mjs` does not exist (a branch from before
    skaile-ai/platform#14520), read `e2e/test-results/**/error-context.md` instead, say
    the packet was missing, and write `n/a (no packet)` in the evidence columns of the
    reports that the evidence cannot fill.

    For each failed test, match the packet against the failure-mode table in `platform/e2e/README.md`:

    | Cause category | Auto-recover? | Action |
    |---|---|---|
    | Infra: `beforeAll timeout` / `ERR_CONNECTION_REFUSED` / `provision_secrets timed out` | Yes | Apply recipe from table, retry once |
    | Seed drift: `teamAdmin.list returns []` / similar empty-list surprise | Yes | `sync-seed`, retry once |
    | Coverage warning: `MCR: must be Array(V8)` | No | Report — test design issue (see scaffolding rules) |
    | UI / API drift: `heading "Foo" not found`, `expected object, received null` | No | Report — spec asserts the old shape; suggest `mode=fix` to triage stale-vs-regression and repair |
    | Persistence race / ambiguous selector / `toHaveCount(0)` false-green | No | Report with diagnosis category; suggest `mode=fix` |
    | Unknown (not in table) | No | Report verbatim — do not guess |

  STEP R3: Apply recoveries and retry once
    Only for auto-recoverable causes. Apply the recipe, re-run the failing specs only (not the full suite). Record whether the retry passed.

  STEP R4: Report
    ```
    ## E2E Run — <timestamp>

    ### Summary
    - <N> passed / <N> failed / <N> skipped / <N> flaky
    - Wall time: <Xs>

    ### Failures (after auto-recovery)
    | # | Spec | Test | Category | Evidence (packet) | Suggested action |
    | 1 | <spec.ts:line> | <test name> | UI/API drift | ARIA snapshot has heading "Bar", not "Foo" | Run `e2e-platform mode=fix` to triage stale-vs-regression + repair |
    | 2 | <spec.ts:line> | <test name> | Persistence race | `POST /trpc/x.update -> 500` before the reload | Run `e2e-platform mode=fix` (or add a wait after the confirming event, before reload) |

    ### Recoveries applied
    - Killed N stale `skaile serve` subprocesses
    - Ran `sync-seed` (test-data.json was 2 mins newer than dist)
    - Restarted e2e proxy (had 2 stuck "stopping" slots)

    ### Next steps
    - <concrete suggestions>
    ```

  EMIT   [e2e-platform] run_complete passing=<N> failing=<N>

  STEP R5: Cleanup services we auto-started (if any)
    Reference the WE_STARTED_BACKEND / WE_STARTED_FRONTEND flags recorded at Step 0 §2 (also visible as the `auto_starting` EMIT line). Dispatch:

    | WE_STARTED_BACKEND | WE_STARTED_FRONTEND | Action |
    |---|---|---|
    | true  | true  | `./scripts/e2e.sh --stop` |
    | true  | false | `./scripts/e2e.sh --stop-backend` |
    | false | true  | `./scripts/e2e.sh --stop-frontend` |
    | false | false | Skip — services were already up at preflight; leave them. |

    Print the script's output verbatim into the report so the user sees what was torn down. If the script reports a port "still up" after stopping, do NOT escalate (broader pkill could kill the user's parallel processes); just include the warning in the report's "Next steps" so the user can decide.
    EMIT   [e2e-platform] cleanup_complete

# ── Mode: fix ────────────────────────────────────────────────────

IF mode = fix

  A failing e2e test is a question, not a problem to silence. The job is to
  restore the suite's truth: update the tests the product intentionally
  outgrew, and raise the alarm on the tests that caught a real bug. The fix is
  OPPOSITE for the two cases, so the triage in F2 is the whole skill — never
  skip it, never make a test lie to get green.

  STEP F1: Reproduce on FRESH services, no retries
    - Pre-flight (Step 0) MUST have reported fresh, non-stale backend +
      frontend. A stale bundle fakes BOTH failures and passes — refuse to
      triage against it (re-run Step 0's stale-service guard if unsure).
    - Run the failing scope with `--retries=0 --workers=1` (the real failure
      mode, not retry-masked). Build the failure packets (STEP R2) and read
      the packet of each failing test: the error, the steps, the browser
      evidence and the ARIA snapshot.
    - If a failure does NOT reproduce locally on fresh services, it is flaky /
      infra, not a spec bug — handle via `mode=run` recovery and do NOT rewrite
      a spec that actually passes (that would be making a test lie in reverse).

  STEP F2: Classify each failure — STALE vs REGRESSION (with evidence)
    For EVERY failing test, decide which it is and PROVE it:

    | Verdict | Means | Evidence to gather |
    |---|---|---|
    | STALE | The product changed on purpose; the test still asserts the old shape (moved selector, renamed label, changed route, new required input) | The PR/commit that changed it (`git log -S "<symbol>"`, blame), a design spec/CLAUDE.md note, the current source, and — for selector/UI drift — a live chrome-devtools MCP inspection |
    | REGRESSION | The product broke; the red test is correct and is doing its job | The feature genuinely fails for a real user — not merely that a selector moved |

    Write the first root-cause claim for each failure before you gather more
    evidence, with the packet item that would prove it wrong. An uncaught page
    error or a failed request argues against STALE only when it belongs to the
    failing step: it happens during that step or just before it, on the page or
    the procedure that the step uses. A request to a route or procedure removed
    on purpose also fails, and that is evidence FOR stale (find the PR that
    removed it). Console noise from other parts of the app is no evidence
    either way.

    A failing test is a SUSPECTED regression until two proofs CONFIRM it.
    Without them the failure can be an artefact of the CI run or of your local
    setup:
    - **The test failed on CI.** CI stops at `--max-failures`
      (`platform/docker/ci/run-e2e.sh`). A stopped run counts the tests it did
      not run as "skipped", and its summary lists only some failures. Read the
      `skaile_platform_e2e` build's test report on Jenkins, or the Teams summary
      (`platform/docker/ci/teams-summary.mjs`), or a later build that ran the
      spec. A test that CI did not run is no evidence either way. For branch work
      that CI has not run yet, the built-bundle proof below is the bar.
    - **The test fails against the built bundle, served as CI serves it.** By
      default `platform/scripts/e2e.sh` serves the frontend from the Vite dev
      server (`dev:noAuth`). Timing-sensitive specs (`platform/e2e/README.md`)
      fail at random there. CI serves a bundle instead:
      `platform/docker/ci/run-e2e.sh` sets `SKAILE_E2E_FRONTEND_MODE=preview`,
      `platform/scripts/e2e.sh` then builds with `vite build --mode development`
      and serves with `vite preview --strictPort`, and `platform/Jenkinsfile.e2e`
      sets the five `VITE_PUBLIC_*` variables and `BASE_URL` / `API_URL` on
      `127.0.0.1`. Do not use `bun run e2e:ci`: it builds in production mode and,
      without `--strictPort`, moves to another port when :3000 is taken.

      The proof swaps the frontend on :3000 and moves the local `frontend/.env`
      aside, then puts both back before F2 continues. If the frontend was
      already up at preflight (`WE_STARTED_FRONTEND = false`), it belongs to
      someone else: get explicit user approval first, as Step 0 §3 requires for
      a restart. Run the six steps in order, from the platform root, each as ONE
      invocation (shell variables do not persist between tool calls):
      1. **Guard, before you touch anything.** If `frontend/.env.e2e-bak`
         exists, an earlier proof did not restore it: STOP and ask the person.
         ```bash
         [ ! -e frontend/.env.e2e-bak ] || echo "STOP: frontend/.env.e2e-bak exists"
         ```
      2. **Swap.** A dev `.env` adds ~13 KB of inlined values to the bundle, which
         then fails the auth-layout size budget in `frontend/vite.config.ts` and
         stops the build.
         ```bash
         ./scripts/e2e.sh --stop-frontend
         [ ! -e frontend/.env ] || mv frontend/.env frontend/.env.e2e-bak
         ```
      3. **Build and serve, all six variables in the same invocation.**
         ```bash
         VITE_PUBLIC_API_URL='http://127.0.0.1:3001' VITE_PUBLIC_BASE_URL='http://127.0.0.1:3000' \
           VITE_PUBLIC_KEYCLOAK_URL='http://127.0.0.1' VITE_PUBLIC_KEYCLOAK_REALM='e2e' \
           VITE_PUBLIC_KEYCLOAK_CLIENT_ID='e2e' SKAILE_E2E_FRONTEND_MODE=preview ./scripts/e2e.sh
         ```
         The build takes several minutes and can outlast the script's port wait.
         Do not run the script again to wait (without all six variables it
         builds a wrong bundle); poll until :3000 listens.
      4. **Run** the scoped spec with the STEP R1 command, but with
         `BASE_URL='http://127.0.0.1:3000' API_URL='http://127.0.0.1:3001'`, as CI
         does. Record the result.
      5. **Restore at once, whatever the result** (pass, fail, or an error in
         steps 2–4), before you classify, escalate (F4/F5) or edit anything:
         ```bash
         ./scripts/e2e.sh --stop-frontend
         [ ! -e frontend/.env.e2e-bak ] || mv frontend/.env.e2e-bak frontend/.env
         ./scripts/e2e.sh   # the dev frontend again, for F3/F6 and for the person
         ```
      6. **Check** that `frontend/.env.e2e-bak` is gone and :3000 serves the dev
         frontend again.

    With both proofs, the regression is CONFIRMED. Without them, it stays a
    SUSPECTED regression (F4). A test that passes against the built bundle is
    flaky or an environment problem: handle it via `mode=run` recovery. Neither
    case is ever a reason to edit the spec.

    Burden of proof is on STALE. Before declaring a test stale, CONFIRM THE
    FEATURE STILL WORKS — e.g. a sibling test still passes, the control still
    performs its action, the API still returns data when called correctly. If
    you cannot prove the feature works, treat it as a SUSPECTED REGRESSION (F4),
    not stale. A plausible-looking selector change is the most common way a real
    bug gets silently rewritten away.

  STEP F3: Fix STALE tests — preserve coverage, never loosen
    Pick the narrowest correct repair:
    - Behaviour still exists, shape moved → REWRITE to the new selector / URL /
      flow. Keep — or TIGHTEN — the assertion; never weaken it to pass.
    - Feature permanently removed → DELETE the spec (git keeps the history).
      Note the resulting coverage gap in the report. Requires approval (F5).
    - Behaviour temporarily unverifiable but returning → `.skip` WITH a reason +
      a tracking note. Requires approval (F5). NEVER `.skip` as a cop-out for a
      selector you could not get working — delete-and-note the gap, or fix it.
    Re-run the rewritten test on fresh services with `--retries=0` until green;
    the passing run is the proof, not the reasoning.

  STEP F4: Handle a REGRESSION — STOP; do not touch the test
    A confirmed (or strongly suspected) regression is NOT a test problem.
    - Do NOT edit, weaken, or `.skip` the test to make CI green.
    - Report it to the human with: the failing test, the user-visible symptom,
      the suspected commit/PR, and the evidence. Recommend a PRODUCT fix.
    - Leave the test red (it is doing its job) unless the user directs otherwise.

  STEP F5: Approval gate — deletions, skips, regressions
    Before DELETING a spec, adding `.skip`, or concluding "regression — needs a
    product fix", present the verdict + evidence and get EXPLICIT user approval.
    Plain rewrites that preserve coverage do not need the gate, but their green
    re-run (F6) is mandatory.

  STEP F6: Verify + lint
    - Re-run every TOUCHED spec on fresh services, `--retries=0 --workers=1`,
      until green. Re-run the whole affected spec FILE too, to catch sibling
      breakage your edit may have introduced.
    - `bunx tsc --noEmit -p tsconfig.json` in `platform/e2e`; then prettier +
      eslint the changed files. Platform uses Prettier + ESLint — NEVER Biome.
    - e2e-only changes need no changeset (only `backend/`+`frontend/` source do).

  STEP F7: Report
    ```
    ## E2E Fix — <timestamp>

    ### Triage
    | # | Spec:line | Test | Verdict | Root cause (PR/commit) | Falsified by (packet) | Action |
    | 1 | <spec.ts:line> | <name> | STALE | #<pr> relabelled X→Y | ARIA snapshot without "Y" | rewrote selector |
    | 2 | <spec.ts:line> | <name> | REGRESSION | suspected #<pr> | no `x.update` 500 in failed requests | REPORTED — needs product fix |

    ### Pilot measurement (skaile-ai/platform#9918; only while that issue is open)
    | # | Fix attempts | First root-cause claim | Held? |
    | 1 | <N> | <claim as first written in F2> | yes / no — <what proved it wrong> |

    ### Regressions found (NOT fixed here — left red on purpose)
    - <test> — <user-visible symptom> — suspected <commit/PR> — recommend <product fix>

    ### Verification
    - <N> rewritten specs green on fresh services (--retries=0); affected files green

    ### Coverage / follow-ups
    - <deleted specs + the gap left>, <unrelated flakes left alone>, <skips + reason>
    ```

    While skaile-ai/platform#9918 is open, copy the "Pilot measurement" table
    into the fix PR body (also when no PR: comment it on skaile-ai/platform#9918),
    so the pilot can be measured from GitHub; a table left only in chat is lost.
    Append it, never replace the body (that drops `Closes #<n>`):
    `gh pr view <pr> --json body -q .body > /tmp/pr-body.md`, stop if the file is
    empty, add the table at the end, then `gh pr edit <pr> --body-file /tmp/pr-body.md`.

  EMIT   [e2e-platform] fix_complete stale=<N> regressions=<N> rewritten=<N> deleted=<N>

  STEP F8: Cleanup services we auto-started (if any)
    FIRST, a safety net for the F2 built-bundle proof: if
    `frontend/.env.e2e-bak` still exists, or :3000 still serves the preview
    bundle (`pgrep -lf 'vite preview'` on macOS, `pgrep -af` on Linux), its
    step 5 did not run. Do step 5 now.
    Then:
    Same dispatch as run mode's STEP R5 — refer to that step's table. Print the
    script's output verbatim; do NOT escalate beyond the script's pkill patterns.
    EMIT   [e2e-platform] cleanup_complete

# ── Mode: add ────────────────────────────────────────────────────

IF mode = add

  STEP A1: Analyze changes — TWO sources; pick by what's actually present

    (a) **Branch-diff mode** (default — "add tests for my unmerged PR"):
    ```bash
    git diff origin/<default_branch>...HEAD --name-only        # full branch diff (platform: main)
    git diff --name-only                    # unstaged
    git diff --staged --name-only           # staged
    ```

    (b) **Gap-discovery mode** — use when the branch diff above is EMPTY (you're on
    `main`, or the features already merged) OR the user asks "what recent features
    need e2e?" / names merged PRs. **Do NOT conclude "nothing to add" just because
    `origin/<default_branch>...HEAD` is empty** — an empty branch diff means there's no *unmerged* work,
    NOT that coverage is complete. Instead, discover recently-merged features and
    cross-reference them against existing specs to find gaps:
    ```bash
    # 1. enumerate recently-merged feature commits (tune the window / scope; if the
    #    window is dry, widen it — `--since="6 weeks ago"` — or report "no recent
    #    feat commits found" rather than silently concluding there are no gaps)
    git -C platform log origin/main --since="2 weeks ago" --pretty='%h %ad %s' --date=short \
      | grep -iE 'feat|^[0-9a-f]+ [0-9-]+ (Add|Support)'
    # 2. read each candidate feature's surface (selectors, routes, testids, PR #)
    git -C platform show <sha>
    # 3. inventory current specs + the specs the team recently ADDED
    git ls-tree -r --name-only origin/main -- e2e/specs | grep '\.spec\.ts$'
    git -C platform log origin/main --since="2 weeks ago" --diff-filter=A --name-only --pretty=format: -- e2e/specs
    ```
    Then grep `platform/e2e/specs/**` for each feature's keywords / PR number — the
    features with NO matching spec are the gaps to propose. (The team often adds
    specs alongside a feature wave, so many recent features are already covered —
    surface only the genuine gaps.)

    IF a `scope`/feature input was provided: focus on that area in either mode
    (filter the diff, or `git show` the named PR commits directly).

    Categorize each changed file (or each merged feature's touched files):

    | Category | Path pattern | Test shape to consider |
    |---|---|---|
    | Frontend route | `platform/frontend/src/routes/` | Navigation, content assertion, impersonation gate |
    | Frontend page | `platform/frontend/src/pages/` | Interaction flow, form fill, assertion on API response |
    | Frontend component | `platform/frontend/src/components/` | Typically covered by Storybook — only add e2e if the component changes an existing journey |
    | tRPC route | `platform/backend/libs/router-trpc/src/routes/` | End-to-end via the UI — don't test routes in isolation (that's `test-integration`) |
    | Backend view | `platform/backend/libs/view/src/` | Assert the UI displays view output correctly |
    | Seed data | `platform/backend/test-data.json` | May require updating existing specs; add new data only if needed for a new test |
    | Schema | `platform/backend/postxl-schema.json`, `schema.prisma` | Wide-reaching — consult user on what to cover |

    Read each file to extract:
    - URL patterns (`/{orgSlug}/...`)
    - testIds (`data-test-id`)
    - Interactive elements (buttons by `name`, placeholders, headings)
    - Keywords that trigger mock events (for workspace-chat changes)

    Read every existing spec under `platform/e2e/specs/` and build a coverage map: what's currently covered, where overlap would be, which specs to edit vs. create.

  STEP A2: Build proposal
    Present a table — each row is one proposed test (or edit):

    ```
    ## Proposed e2e plan

    | # | What it verifies | Target spec | Pattern | Selectors to live-verify | Session mode |
    | 1 | /acme/billing page loads with monthly total | NEW billing.spec.ts | navigation + content | heading "Billing", text /\$\d+\.\d{2}/ | mock |
    | 2 | Invite email field accepts + rejects formats | EDIT invite-lifecycle.spec.ts | form interaction | input[type=email], "Send Invite" btn | mock |
    | 3 | Deleting a session fires confirmation modal | NEW session-delete.spec.ts | confirmation modal | "Delete session" btn, dialog "Are you sure" | local |

    ### Skipped (already covered)
    - Teams CRUD → covered by `specs/multi-user/teams.spec.ts` (#1)
    - Role filtering → covered by `specs/multi-user/sharing.spec.ts` (#3)

    ### Duplication warnings
    - Item 2 overlaps with `invite-lifecycle.spec.ts` test #2 — recommend EDIT rather than a new spec.

    ### Session mode reasoning
    - Item 3 uses `local` because it exercises session lifecycle; others use `mock` for speed.

    ### Impersonation plan
    - Item 1: user-bu-1 (project owner, sees billing)
    - Item 2: user-it-1 (ItAdmin, has Invite button)
    - Item 3: user-bu-1 + pxl-mock-roles=User (non-admin path)
    ```

    Keep it TIGHT. Default to fewer tests, not more. For each proposed test, ask:
      - Does an existing spec already cover this flow? → SKIP, note in "Skipped" section.
      - Is this a component-level concern better tested by Storybook? → SKIP, note why.
      - Is this a backend concern better tested by `test-integration`? → SKIP, note why.

    **Feasibility gate — DROP (don't force) anything in these categories; note in
    the proposal that it's unit-tested instead.** The stateless harness + Playwright
    make several feature classes infeasible or irreducibly flaky:
      - **Agent / LLM-driven** (needs a live assistant/agent turn → container
        cold-wake + a model response): @mention routing, chat replies, assistant
        panels, onboarding *conversation*, anything asserting an echo round-trip.
        Cold-wake is the #1 flakiness source. Assert **routing / URL / shell render
        that settles BEFORE the wake**, never the reply.
      - **Unreachable hydrated state** (a *stateless-seed* limitation, not a
        categorical impossibility): seed sessions are Closed/Hibernated with no live
        writable mount, so resource-tree files, file-viewer edit, HTML preview, and
        "list the uploaded file" can't be reached deterministically here. (A future
        stateful-mode harness could cover these.)
      - **Browser-intercepted input**: `Ctrl+Shift+W`, `Ctrl+P` (Chromium swallows
        them); HTML5 native drag-and-drop (Playwright can't drive it reliably).
      - **Visual-only / external**: avatars, spinners, OG cards, native Web Share
        sheet, SharePoint/Office embeds.
    For a feature that's mostly in these classes, propose only its deterministic
    UI slice (e.g. the route renders, a control is present) and say what's deferred.

    **Determinism guards — keep these in mind here, apply them when writing in STEP A5:**
      - After a mutation whose `waitForResponse` returns 200, a follow-up reload may
        still not see the write (SSE broadcast + commit run in parallel) — add
        `await page.waitForTimeout(500)` before the reload (per E2E-GUIDE).
      - Prefer `locator(...).filter({ has })` row scoping over `xpath=..` parent hops.
      - Live-verify selectors via chrome-devtools — but it hits the *shared* `:4000`
        backend (state may be polluted), NOT a clean per-spec backend.

    **Onboarding/assistant gotcha:** e2e users default `onboardingCompleted: true`
    (`NODE_ENV === 'test'`), so the first-run welcome-session is suppressed. To test
    it, flip a user unboarded via the PlatformAdmin `userAdmin.setOnboardingCompleted`
    procedure (or `resetAssistantOnboarding`) in `beforeEach`. Avoid non-Latin-1
    glyphs (e.g. `✕`) in test titles — they break the `x-test-test-title` HTTP header.

  STEP A3: User approval gate
    > "Review this plan. Reply with one of:
    >   approve            — proceed with all items
    >   approve N,M        — proceed with only these items (drop the rest)
    >   narrow: <text>     — narrow the diff scope and re-analyze
    >   skip N: <reason>   — drop item N from the plan
    >   edit N: <desc>     — change what item N covers (re-propose)
    >   cancel             — abort"

    Loop until `approve` / `approve N,M` / `cancel`.

    DO NOT write any file until explicit approval.

  STEP A4: Live UI inspection (skip if live_inspect=false)
    For each approved item:
      - Use chrome-devtools MCP (`mcp__chrome-devtools__*` tools) to navigate the relevant page with the impersonation set via `evaluate_script`.
      - Take a snapshot (`take_snapshot`).
      - Verify each proposed selector actually exists in the snapshot.
      - Record the actual accessible names / roles.

    IF any selector doesn't resolve:
      Report the drift to the user with alternatives from the snapshot:
        > "Item N: expected `heading 'Billing'`, but current DOM has `heading 'Billing Overview'` (level=1).
        >  Use the new wording? (yes/no/cancel item N)"

    The goal is to avoid the stale-heading flakiness pattern — if the UI moved, we catch it before writing a spec that would immediately fail.

  STEP A5: Write specs
    For each approved item:

    1. **Pick a template** from existing specs that most closely matches the pattern:
       - Navigation + content → `specs/admin-sidebar-swap.spec.ts`, `specs/new-project-modal.spec.ts`
       - Workspace/chat → `specs/message-flow.spec.ts`
       - Admin tRPC + UI mix → `specs/multi-user/invite-lifecycle.spec.ts`
       - Session lifecycle → `specs/session-lifecycle.spec.ts`
       - Simple API-only → `specs/multi-user/teams.spec.ts`

    2. **Apply scaffolding rules** (from platform/e2e/CLAUDE.md):
       - Shared `page` fixture. Never `browser.newContext()`.
       - `startBackend('file', testInfo)` + `stopBackend` iff the spec mutates state, creates sessions, or needs isolation. Skip for read-only specs.
       - Impersonation via `page.addInitScript` setting `pxl-mock-user` (and `pxl-mock-roles` if non-admin).
       - Org-scoped slug URLs.
       - `getByRole` over `getByText`. Disambiguate with `.first()` / `{ exact: true }` when needed.
       - Use the selectors from Step A4 (the live-verified ones), not the ones from the initial proposal.

    3. **Guard against known flakiness patterns** (from CLAUDE.md):
       - Ambiguous selector → anchor on page-body heading, not sidebar link
       - Persistence race → small wait after confirming event, before reload
       - Cache hydration race → wait for a known list member first, then assert absence of target

    4. **Raw fetches**: if the spec uses raw `fetch()` for test-only endpoints AND `startBackend('file')`, pass `getTestHeaders(testInfo)` so the fetch hits the same per-spec backend.

  STEP A6: Verify the new specs
    Run ONLY the newly-written / edited specs (not the full suite) for faster feedback:
    ```bash
    cd e2e
    bunx playwright test <new-spec-paths> --retries=0 --workers=1 --reporter=dot --max-failures=3 \
      2>&1 | tail -60
    ```
    Same reasoning as Step R1 for the flags. If a new spec fails and the dot output is too terse to diagnose, re-run THAT one spec with `--reporter=list` and no tail.

    IF failures:
      Apply the same classification as `run` mode's Step R2. Auto-recover infra failures and retry. For spec-design failures, report verbatim — do not modify assertions to make them pass.

  STEP A7: Report
    ```
    ## E2E Add — <timestamp>

    ### Analysis
    Diff scope: <origin/<default_branch>...HEAD | user scope>
    Files changed: <N>, categorized:
    - frontend routes: <list>
    - frontend pages: <list>
    - tRPC routes: <list>
    - ...

    ### Plan (approved)
    | # | What | Spec | Pattern |
    | 1 | ... | NEW billing.spec.ts | navigation + content |

    ### Live UI verification
    | # | Selector proposed | Actual | Action |
    | 1 | heading "Billing" | heading "Billing Overview" | Updated selector |

    ### Written
    - NEW platform/e2e/specs/billing.spec.ts (3 tests)
    - EDIT platform/e2e/specs/multi-user/invite-lifecycle.spec.ts (2 tests added)

    ### Results
    - 5 new tests → 5 passed / 0 failed

    ### Coverage notes
    - What's NOT covered (user's decision): <items skipped in approval step>
    - Follow-ups: <stateful-mode needed for X, Storybook story missing for Y>
    ```

  EMIT   [e2e-platform] add_complete specs_written=<N> tests_added=<N>

  STEP A8: Cleanup services we auto-started (if any)
    Same dispatch as run mode's STEP R5 — refer to that step's table. Print the script's output verbatim, do NOT escalate beyond the script's pkill patterns.
    EMIT   [e2e-platform] cleanup_complete

# ── End modes ────────────────────────────────────────────────────

CHECKLIST
  - [ ] Pre-flight ran (all modes) — services confirmed FRESH (stale guards green)
  - [ ] (add) Plan was presented BEFORE any file was written
  - [ ] (add) User explicitly approved the plan
  - [ ] (add) Live UI inspection caught selector drift before write (when live_inspect=true)
  - [ ] (add) New specs use shared `page` fixture + org-scoped slug URLs + scaffolding rules
  - [ ] (fix) EVERY failure classified stale-vs-regression WITH evidence before any edit
  - [ ] (fix) "Stale" verdicts proved the feature still works (not just a moved selector)
  - [ ] (fix) Regressions reported to the human + left red — never edited/skipped to pass
  - [ ] (fix) Deletions / `.skip` got explicit user approval; rewrites preserved/tightened assertions
  - [ ] (fix) Touched specs AND their full files re-run green on fresh services (--retries=0)
  - [ ] (run) Failures categorized, infra auto-recovered, spec-design failures reported not auto-fixed
  - [ ] Report includes follow-ups + coverage notes
  - [ ] (fix) After a built-bundle proof: `frontend/.env` is back and :3000 serves the dev frontend (F2 proof step 5, before F3–F5)
  - [ ] (all) Cleanup ran ONLY for services we auto-started — pre-existing services left untouched (Step R5 / F8 / A8 dispatch table)

---

## Integration

- **Called by:** human or `implement` skill (after a user-facing feature lands)
- **Calls:** `platform/scripts/e2e.sh` (auto-start FE+BE when missing; `SKAILE_E2E_FRONTEND_MODE=preview` serves the frontend as a built bundle, as CI does, for the F2 regression proof; selective `--stop-backend` / `--stop-frontend` / `--stop` for end-of-mode cleanup of only services this skill put up), chrome-devtools MCP (via `mcp__chrome-devtools__*` tools, for live inspection), `sync-seed-data.js` via `bun run sync-seed`
- **Delegates to:** `verify-ui` (when user wants visual coverage alongside specs), `test-e2e` (when user asks about scaffolding a fresh e2e setup for a different package), **the human** (`fix` mode escalates a confirmed/suspected regression instead of editing the test to pass)
- **Reads:** `platform/e2e/CLAUDE.md`, `platform/e2e/README.md`, `platform/e2e/E2E-GUIDE.md`, existing specs under `platform/e2e/specs/**`

## Known limitations

- **Stateful mode is out of scope.** Current suite is all `e2e:stateless`. If a PR needs stateful coverage, note it as a follow-up in the report; don't attempt to scaffold a parallel stateful flow.
- **Flow-execution specs stay skipped.** `specs/flow-execution.spec.ts` requires docker + a real LLM — see the spec's own comment for the prerequisite checklist. `mode=run` will not try to un-skip them.
- **Does not scaffold new e2e harnesses.** For a brand-new Playwright setup (new forge app, new CLI package), use `test-e2e` instead.

## Mistakes to avoid

| Mistake | Instead |
|---|---|
| Running `bun run e2e:stateless` against a stale `dist/` | Backend crashes at boot — `Cannot find module .../e2e.js` (missing trampoline) or `Cannot find module '@skaile/...'` (orphaned output from a package rename). Use `./scripts/e2e.sh` (it clean-rebuilds when `dist/` is stale), or run `cd backend && rm -rf dist && bun run build` first. A plain incremental `bun run build` does not prune orphaned files. |
| Writing specs without live-verifying selectors | Use chrome-devtools MCP first; UI drifts faster than specs |
| `browser.newContext()` for impersonation | `page.addInitScript` on the shared `page` fixture (coverage depends on it) |
| Asserting on `getByText('Dashboard')` etc. | Use `getByRole('heading', { name: ... })` or enabled interactive elements — sidebar links match text before page body loads |
| Hardcoding `proj-1` / `proj-2` / `proj-3` in URLs | Use slugs: `inventory-tracker`, `hr-onboarding`, `expense-reports` |
| Assuming `PlatformAdmin` sees all projects | Default mock user (`test`) owns no seed projects. Use `user-bu-1` / `user-bu-2` to see content. |
| Skipping the approval gate in `add` mode | The gate is the entire point — it prevents spec sprawl |
| Calling a test a confirmed regression because it fails locally | Prove it failed on CI (a run stopped at `--max-failures` lists only some failures, and counts the tests it did not run as "skipped") and that it fails against the frontend built the CI way (`SKAILE_E2E_FRONTEND_MODE=preview`), not only under the Vite dev server. Until then it is a suspected regression |
| Rewriting a failing spec to green without triage | `mode=fix` STEP F2: classify stale-vs-regression with evidence FIRST; a moved selector and a real bug look identical until you check the feature works |
| Weakening an assertion / adding a blind wait to pass | Never make a test lie. Rewrite to the new shape (keep/tighten the assertion), or report the regression |
| `.skip`-ing a test you couldn't get working | That's a cop-out. Delete-and-note the gap (feature gone) or fix it; `.skip` is only for temporarily-unverifiable-but-returning behaviour, with a reason |
| Triaging against a stale backend/frontend | Re-run Step 0's stale guards; a stale bundle fakes both failures AND passes |
