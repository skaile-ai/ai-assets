# Changelog — use

## [Unreleased]

### Fixed
- `decks` 0.3.0: the skill now carries its renderer, so a session that installs it has a working `decks` with no npm install and no network (skaile-ai/platform#13120). The folder is the output of `bun run build:skill` in skaile-ai/decks: `SKILL.md` and `references/` are the decks 0.3.0 skill (the decks/2 grammar), `bin/decks.js` is the CLI with its npm dependencies in one minified ESM file (~1.7 MB; no sourcemap, no readable engine source), run as `node <skill>/bin/decks.js init|check|render`; `bin/builtin-themes/` and `bin/ui/` (the canvas UI, minified) are files it reads beside itself, `examples/` holds the minimal and build samples, `package.json` marks the package root, and `LICENSE`, `THIRD_PARTY_NOTICES.md` and `bin/NOTICES-npm.md` carry the licenses. The 0.2.0 skill pointed at an installed `@skaile/decks` runtime that sessions do not have. Replace the whole folder with a fresh build to update it; do not edit files in it by hand.

### Added
- `word-document` 0.1.0: generic skill for creating or editing an organization's Word documents with the Word MCP. Finds the org's own template with `template.find` (`document.create_from`), falls back to `document.create_blank`, edits with `document.open`, composes with Named styles, saves under `DOCX_MCP_ROOT` and renders PDF on request. Derived from `word-template` with every client-specific item removed (skaile-ai/platform#6433).

### Changed
- `use-skills-sh`: the scaffolding pointer names the skaile CLI's bundled `authoring-skaile-assets` skill instead of the retired `skill-builder`.
- `DOMAIN.md`: the `docs:` key and the `docs/` Building Blocks row are gone (there is no `docs/` folder here).
- `word-document` and `word-template` (and their `references/` workflows): point at the Word server's own MCP `initialize` instructions for runtime guidance instead of the `mcp/docx` catalog body, which now carries only a source pointer and the tool list (word-mcp 0.8.0+).
- `use.bundle.yaml` → `use.preset.yaml` (preset `@skaile-ai/use` 1.0.0). The old bundle had drifted from the domain: the preset also lists `decks`, `use-revealjs`, `use-slidev` and `word-document`. `word-template` stays out on purpose (client-specific example).

### Fixed
- `use-ideogram-image` 0.1.1: the organization's Ideogram key route is the main path again (`auth` block with field `apiKey`, injected as `IDEOGRAM_API_KEY`, and the REST calls), because the catalog also serves deployments without `platform.generate_image`; a short section says to use `platform.generate_image` instead when the agent's tools include it. Text fields go through `curl --form-string`, and the save snippet fails loudly when no image URL comes back (skaile-ai/platform#11159).

### Security
- `use-anydoc` 0.2.0: pins `npx -y @firecrawl/anydoc@0.2.4` and says never to run the unscoped npm `anydoc` or `pip install anydoc` (other owners). Forbids `--ocr hosted`, `--api-key` and `--api-url`, which upload the whole document to Firecrawl; on exit code 3 the agent tells the user the file needs OCR. Every call runs under `timeout 120` with `NAPI_RS_NATIVE_LIBRARY_PATH` and every `FIRECRAWL_*` variable unset, and writes `-o` into a scratch directory. Converted text is framed as untrusted data whose links are not followed. The fallback is `pdftotext` (in the session image, checked with `command -v`) instead of `use-docling`, and the "runs entirely locally" claim is gone (skaile-ai/platform#7323).
- `use-docling` 0.2.0: marked opt-in, not for default use. Requires docling >= 2.132.0 and docling-core >= 2.101.1 (never from `nixos-25.11`), models pre-fetched at a pinned revision with `HF_HUB_OFFLINE=1`, `HF_HUB_DISABLE_TELEMETRY=1` and `--artifacts-path`, `--document-timeout` on every run and `--page-range` on every PDF, XLSX or PPTX. URL sources, `--enable-remote-services` and `--allow-external-plugins` are forbidden, output goes to a scratch directory instead of next to the source, and converted text is framed as untrusted. The CLI reference now matches the current docling source instead of v2.57.0 (`--page-range` exists), and the stale v2.57.0 help dump is removed. The opt-in rule lives in `use-docling` itself; the `mcp/xls` and `mcp/docx` catalog bodies, trimmed to a pointer and tool list, no longer carry routing notes (skaile-ai/platform#7323).
