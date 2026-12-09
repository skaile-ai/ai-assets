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

# Minified: no line-leading comments in any shipped JavaScript except the
# vendored third-party skailify-core.js, which is copied as built upstream.
commented=""
while IFS= read -r f; do
  case "$f" in */skailify-core.js) continue ;; esac
  if grep -qE '^[[:space:]]*(//|/\*\*)' "$f"; then commented="$commented ${f#"$ROOT"/}"; fi
done < <(find "$SKILL" -name '*.js')
assert_eq "" "$commented" "every shipped .js is minified (no source comments)"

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
