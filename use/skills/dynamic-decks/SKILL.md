---
name: dynamic-decks
description: "Use when asked to build, write, check or render a presentation, deck or slides as HTML that must adapt to the screen - phone, tablet, portrait or 16:9 - or that should use animated arrows, or an existing deck.yaml built on a template set (definitions/, themes.yaml). Also use to create a template set for a new brand. For a fixed 16:9 or A4 page, a PDF or a PowerPoint file, use the decks skill instead. Runs on the installed @skaile/dynamic-decks runtime."
metadata:
  version: "0.2.1"
---

# Dynamic decks

Use the installed `@skaile/dynamic-decks` runtime for fluid-aspect Skaile
presentations: one HTML file whose slides re-flow from a portrait phone to
16:9. This skill routes to the authoring instructions shipped with that
runtime; those files own the deck format, the template sets, the design
rules and the checks.

## Which tool

Ask one question first: does the deck have to adapt to different screen
shapes? If yes, or if it should have animated arrows, use this skill. For a
fixed 16:9 or A4 page, a PDF, a PowerPoint file, charts or a customer's
PowerPoint master, use the `decks` skill instead. If nothing in the request
settles it, ask the user that one question. Do not render both.

## Locate and verify the runtime

Run:

```sh
command -v dynamic-decks
dynamic-decks paths --json
```

Read the returned `skill` file before authoring. It gives the authoring loop
(`init`, `templates`, `check`, `render`) and routes to the deck format,
the template-set guide and the schema reference beside it. `packageRoot`
identifies the runtime package and `sets` the bundled template sets. Use the
paths from the installed CLI instead of assuming a checkout or a
project-local `node_modules`.

Verify that `packageRoot/package.json` names `@skaile/dynamic-decks` at
version `0.2.1`. This wrapper targets that version. If the CLI, the package or
the matching version is unavailable, report the missing platform runtime and
the failed command. Do not install an unpinned package with `npx`, `bunx` or
a package manager, and do not substitute another renderer.

## Author, check, render

Follow the installed skill. Do not guess template or region names:
`dynamic-decks templates` is the contract. `dynamic-decks check` reports
every defect at once; fix them all before rendering. Content that exceeds a
region's limit needs a content or template decision, not shrinking.

Report honestly what the render says. `fonts linked` means the deck needs
the network when shown. `artwork placeholders: ...` means slides show dashed
frames instead of the logo or illustrations: run `dynamic-decks media`, render
again, and never hand such a deck over as finished.

Look at the rendered HTML at two shapes at least, 16:9 and portrait;
automated checks do not establish design quality or verify factual claims.
Deliver links to the produced HTML and report any check failures.
