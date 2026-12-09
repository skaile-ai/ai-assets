#!/usr/bin/env bash
#
# use/skills/decks/ is a build of the private skaile-ai/decks renderer
# (`bun run build:skill`), published in this public repository minified only.
# The decks build refuses to write a sourcemap or readable source, but that
# guard lives in the private repo; this one holds where the files ship, so a
# partial copy or a hand edit cannot publish engine source here.
#
# It sits in scripts/, not beside the skill: a test next to a skill is copied
# into every consumer with it (see run-tests.sh).

set -uo pipefail
ROOT="${REPO_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && git rev-parse --show-toplevel)}"
source "$ROOT/scripts/lib/assert.sh"

SKILL="$ROOT/use/skills/decks"
# The stamp and version checks read JSON with node; without it they would compare "" with "".
assert_true "node is available" bash -c "command -v node >/dev/null"
command -v node >/dev/null || assert_done
assert_true "use/skills/decks/bin/decks.js exists" test -f "$SKILL/bin/decks.js"
[ -f "$SKILL/bin/decks.js" ] || assert_done

maps="$(find "$SKILL" -name '*.map' | sed "s#^$ROOT/##")"
assert_eq "" "$maps" "no sourcemap files"

typescript="$(find "$SKILL" \( -name '*.ts' -o -name '*.tsx' -o -name '*.mts' -o -name '*.cts' \) | sed "s#^$ROOT/##")"
assert_eq "" "$typescript" "no TypeScript source"

srcdirs="$(find "$SKILL" -type d -name src | sed "s#^$ROOT/##")"
assert_eq "" "$srcdirs" "no src/ directory"

pointers="$(grep -rl 'sourceMappingURL' "$SKILL" | sed "s#^$ROOT/##")"
assert_eq "" "$pointers" "no sourceMappingURL anywhere"

# Every .js, .mjs and .cjs. Minified, by two signals: no line-leading comment of any form (`//`, `/*`,
# `/**`, `/*!`), and minified in shape. Readable source runs ~40 bytes a line;
# a minified file is a few long lines (bin/decks.js: ~1,600 bytes a line, its
# newlines all inside template strings), so a file over 3 lines must average
# 200+ bytes a line. Absence of comments alone would pass a readable build.
commented=""
sparse=""
while IFS= read -r f; do
  rel="${f#"$ROOT"/}"
  if grep -qE '^[[:space:]]*(//|/\*)' "$f"; then commented="$commented $rel"; fi
  lines="$(wc -l < "$f" | tr -d ' ')"
  bytes="$(wc -c < "$f" | tr -d ' ')"
  if [ "$lines" -gt 3 ] && [ $((bytes / lines)) -lt 200 ]; then sparse="$sparse $rel"; fi
done < <(find "$SKILL" \( -name '*.js' -o -name '*.mjs' -o -name '*.cjs' \))
assert_eq "" "$commented" "no shipped .js/.mjs/.cjs has a source comment"
assert_eq "" "$sparse" "every shipped .js/.mjs/.cjs is minified in shape (200+ bytes a line)"

# What `node <skill>/bin/decks.js` relies on, which a partial copy can drop.
assert_true "bin/decks.js is executable" test -x "$SKILL/bin/decks.js"
assert_eq "#!/usr/bin/env node" "$(head -1 "$SKILL/bin/decks.js")" "bin/decks.js has the node shebang"
assert_eq "module" "$(node -p "require('$SKILL/package.json').type")" "package.json marks the folder as ES modules"

# The skill and the runtime describe one version, and the stamp names the
# decks commit and the bundle digest, so a rebuild can be checked byte for byte.
skill_version="$(awk '/^  version:/ { gsub(/[" ]/, "", $2); print $2; exit }' "$SKILL/SKILL.md")"
pkg_version="$(node -p "require('$SKILL/package.json').version")"
assert_eq "$pkg_version" "$skill_version" "SKILL.md metadata.version matches package.json version"

stamped="$(node -p "require('$SKILL/package.json').skaile.bundleSha256")"
actual="$(node -e "process.stdout.write(require('crypto').createHash('sha256').update(require('fs').readFileSync('$SKILL/bin/decks.js')).digest('hex'))")"
assert_eq "$stamped" "$actual" "package.json skaile.bundleSha256 is the sha256 of bin/decks.js"

commit="$(node -p "require('$SKILL/package.json').skaile.sourceCommit")"
assert_true "package.json skaile.sourceCommit is a clean 40-character commit" bash -c "[[ '$commit' =~ ^[0-9a-f]{40}$ ]]"

assert_done
