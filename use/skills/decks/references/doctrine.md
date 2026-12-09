# Authoring doctrine

The judgement calls the engine cannot make for you: what to say, how much to
put on a slide, and which block type fits. `decks check` enforces the
grammar, the limits and the fit; `check --render` measures the result.
Everything on this page is discipline you apply while drafting.

## Pyramid principle

Lead with the conclusion, then the argument, then the detail. Never build up
to the point: a reader who stops after slide 3 should already know the
recommendation.

- The first slides state the answer, not the topic: the cover's subtitle, or
  an early `core/verdict` slide.
- Each slide's message is one node of the argument. Read the messages alone,
  in order, and they should be the argument's outline.
- Evidence slides (cards, comparison, chart, metrics) come after the claim
  they support, never before it as unexplained context.

This is the `storyline.md` shape from SKILL.md: one governing thought, then a
message and its evidence per slide. Write the message first and the evidence
second, on every slide.

## Messages, not topics

The `# ` heading is the slide's message. A topic makes the reader infer the
point from the body; a message states it. No full stop at the end: it is a
headline. The one exception is a closing slide that quotes a tagline.

| Topic (weak) | Message (strong) |
|---|---|
| `# Q3 revenue` | `# Revenue grew 18 % while headcount stayed flat` |
| `# Comparison of options` | `# Option B wins on cost and time, loses on brand control` |
| `# Next steps` | `# Three approvals block the March launch` |

If you cannot turn a heading into a message, you do not know the slide's
point yet. Fix the argument, not the wording.

### One emphasised span, on the word that carries the claim

`==span==` sets part of the message in the brand colour. **One span per
message**, on the verb or the noun the claim turns on:
`# Time spent ==producing==, not advising`. Never on a function word, and
never on the whole message, which singles nothing out. A deck with an
emphasised word on every slide has taught the reader to ignore it; leave
most messages without one.

The span exists only in the message. In a block, emphasis is the block's
job: a chart's `highlight`, a quadrant's or a card's `tone`, the third column
of `core/comparison`.

## Density

A slide carries one claim and the evidence for it. The engine's limits keep
a block from absurd lengths, but a slide can be inside every limit and still
be too much.

- **16 px is the recommended minimum text size.** `check --render` reports
  text below it as `text-too-small`, and a theme type step below it as
  `theme-type-too-small`. Both are recommendations for legibility: they never
  fail a check, not even `--strict=all`, so do not split or cut a slide only
  to clear one.
- **Text never shrinks to fit.** Content that does not fit its box is
  `clipped-content`, `overflow-*` or `footer-overlap`, or statically
  `no-layout-fits`. None of these is fixed by making something smaller: the
  slide is carrying two claims, so split it.
- **One evidence block per claim is the default.** A second block belongs on
  the slide only when the claim needs both, as in a chart with the one
  paragraph that explains it (`core/split`).
- **Write to half the limit.** A card's lead may be 110 characters; one that
  long reads as a paragraph. Shorter text gives the layout room, and a
  reviewer room to edit without breaking the fit.
- **Sparse is allowed.** A cover, a section break or a single statement is
  meant to be empty. Never add filler to make a slide look full; if a slide
  looks thin, it is usually half of the previous one, or a claim without its
  evidence.

## Which block type

Pick by what the slide is doing, not by which type looks best. `decks schema`
has each type's props and limits.

| The slide is about... | Use | Not |
|---|---|---|
| The deck's title, or its closing line | `core/hero` | a `core/statement` (that is one number) |
| A decision or recommendation | `core/verdict`, with its conditions | a paragraph: it will not read as *the* answer |
| Two options against each other, row by row | `core/comparison` (the third column is the preferred option) | `core/table` (nothing marks the winner) or `core/cards` (loses the row alignment) |
| Plain reference data, nothing to recommend | `core/table` | `core/comparison` (keep the preferred column for a real recommendation) |
| Headline numbers, KPIs | `core/metrics` | numbers buried in prose or a table |
| One number that is the whole slide | `core/statement` | `core/metrics` with one item |
| A trend or a magnitude over categories or time | `core/chart` | a table of raw numbers, when the shape is the point |
| How a number got from one level to another | `core/chart kind=waterfall` | two metrics (they hide the bridge) |
| Where options sit on two dimensions | `core/matrix` | a 2x2 of cards (no axes, so no claim about position) |
| Market sizing: TAM, SAM, SOM | `core/rings` | a chart (it invites a proportion comparison) |
| A process: stages that hand off to each other | `core/flow` | `core/list marker=number` (a checklist, no handoff) |
| Two to four steps, each with a line of detail (and a period, when the process has a time axis) | `core/process` | `core/flow` (a stage is one short text) |
| Phases one after another, on a time axis | `core/roadmap` | `core/gantt` (draws overlap there is none of) |
| Workstreams that overlap, with owners and milestones | `core/gantt` | `core/roadmap` (each row starts where the last ended) |
| Dated events in the past | `core/timeline` | `core/roadmap` (that is a plan) |
| An agenda or an ordered task list | `core/list marker=number` | `core/flow` |
| Pros and cons of one thing | two `core/list`s, `marker=plus` and `marker=minus`, in `core/columns` | `core/comparison` (that compares two things) |
| Open questions with no answer yet | `core/list marker=question` (each in a numbered circle, so the room can say "question 2") | `core/list marker=number` (plain numerals read as the steps of a plan) |
| Status of several items | `core/status` | a list with coloured words |
| Short, independent points, each with a title | `core/cards` | `core/columns` of prose (no title per point) |
| Two or three blocks of continuous text | `core/columns` of `core/prose` | `core/cards` |
| Four parts that make one whole | `core/puzzle` | four cards (they claim nothing about fitting together) |
| A client case: problem, intervention, outcomes | `core/case` | cards (loses the before and after) |
| The team | `core/people`, or `core/profiles` with a shared line of detail | cards with names in the titles |
| Someone's own words | `core/quote` | a paragraph in quotation marks |
| Evidence the audience must read: a screenshot, a diagram | `core/figure` | decoration: an image with nothing to read |
| An image with numbered labels | `core/callouts` | a figure with the labels in prose |
| A set of photographs | `core/gallery` | several figures |
| A visual no type draws | `custom`, sparingly | reaching for it before checking every type above |

The table picks the block. A library's layouts (`skaile@1`,
`consulting@1`, `fabric@1`) give the same block a designed arrangement: list
the library first and the engine picks its layout when one accepts the block,
or name one with `layout:`.

### The one box a deck never draws

> **Never use the text box with one accent-coloured edge again: it is the
> hallmark of AI-generated slides and must be avoided in decks.**

A panel of text with a coloured bar down one side is the most recognisable
tell of a generated deck. The rule is about the picture, so it holds however
the box arrives: a `custom` block with a `border-left`, a theme that tints one
edge, a style override. The engine draws none; tests/accent-edge.test.ts
fails the build if its own stylesheets grow one back. A theme or a custom
block you write is outside what that test reads, which is why the rule is
written here as well.

A quote is a card: `core/quote` draws a surface with a hairline all the way
round and a large opening quotation mark, then the words and the
attribution. So:

- **Do not type quotation marks.** The engine draws the opening mark; your
  own would print it twice.
- **Give the attribution**, `name` and `role`. A quote with no attributable
  source is not evidence.

### Easy to misuse: matrix, rings, statement, flow

**`core/matrix` argues placement, not measurement.** Its job is "these four
groups; we are in that one". Quadrants are placed by order, never by
coordinate, so do not use it when the point is how far along an axis
something sits; that is a chart. Give the recommended quadrant a `tone` and
say in the message what being there means. A 2x2 with nothing marked has
drawn a picture and made no claim.

**`core/rings` is a labelled diagram, not a chart.** Its radii are fixed, so
the areas carry no information. A rings slide claims two things: that the
three markets nest, and what the three numbers are. Never let the slide
imply anything about their relative size. Cite the source of the three
numbers in the slide's `source:`; a market size without provenance is the
first thing an investor challenges.

**`core/statement` spends a whole slide on one number.** That number has to
be the argument, with the label and the sentence that make it checkable.
Reaching for it because a slide looks plain gives you a poster with nothing
on it.

**`core/flow` asserts that each stage hands off to the next**, and its
chevron style says so even more strongly. Use it for a process. For
workstreams that run in parallel, use `core/gantt`, which draws two things
at once as two things at once.

### When an image earns a slide

`core/figure` is for evidence the audience has to read: a screenshot, a
diagram, a chart exported from elsewhere, with alt text and a caption so the
reader knows what they are looking at. An image that carries no evidence is
not a reason for a slide. Images are embedded as `data:` URLs; the rendered
deck makes no network request.

## Ids on slides people link to

The viewer opens `#<slide id>` directly, and a reviewer's comment, a lock and
a canvas link all attach to ids. A slide without `{#id}` gets a slug of its
message, which changes when the wording does. Give every slide an explicit id,
and run `decks check --write` once the deck is clean so every block and item
id is written into the file too.
