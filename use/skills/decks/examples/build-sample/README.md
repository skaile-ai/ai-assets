# A bound template and its data

`template.md` is a bound template: a decks/2 deck with an `input` schema
and `{{…}}` bindings. `jobs.jsonl` holds two jobs, one JSON object per line
(`{"job": "<id>", "data": {...}}`). One command builds a deck folder per job:

```sh
decks build examples/build-sample/template.md --batch examples/build-sample/jobs.jsonl --out build/
```

`build/library-move/` and `build/garden-rebuild/` each hold `deck.md`,
`deck.html`, `deck.lock.json`, `build-result.json` and the deck store
(`.decks/`). Each `deck.md` is an ordinary decks/2 deck, so `decks check`,
`decks render` and `decks canvas` take it as they take a hand-written one.

- **The schema is strict.** With `additionalProperties: false`, a key the
  schema does not name fails that job (`build:data-unknown-key`). The other
  jobs still build.
- **`repeat` makes slides and items.** The second slide is repeated once per
  workstream, and each note and figure once per entry in its array.
- **A rebuild keeps people's edits.** Building again into the same `--out`
  merges the template's change with what people changed since the last
  build. A change to a pinned slide becomes a proposal, and the job needs
  review (exit 4).

`decks build --help` lists every flag, and the source repository's model
doc ("Templates and `decks build`") describes the run.
