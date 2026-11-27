#!/bin/sh
# Static checks for the skill: frontmatter, size limits, links, shell syntax, brief output.
set -eu
LC_ALL=C; export LC_ALL
cd "$(dirname "$0")/.."
S=skills/agy-codex-claude-develop
fail() { echo "FAIL: $*" >&2; exit 1; }
[ -f "$S/SKILL.md" ] || fail "missing SKILL.md"
head -n1 "$S/SKILL.md" | grep -qx -- '---' || fail "SKILL.md must start with frontmatter"
grep -qx 'name: agy-codex-claude-develop' "$S/SKILL.md" || fail "name must match folder"
desc=$(awk '/^description:/{f=1;next} f&&/^---/{exit} f{sub(/^  /,"");printf "%s ",$0}' "$S/SKILL.md")
[ ${#desc} -le 1024 ] || fail "description is ${#desc} chars (> 1024)"
lines=$(wc -l < "$S/SKILL.md"); [ "$lines" -le 220 ] || fail "SKILL.md has $lines lines (> 220)"
grep -Eoh '\]\((references|scripts)/[^)#]+' "$S/SKILL.md" "$S"/references/*.md | sed 's/.*](//' | sort -u |
  while IFS= read -r l; do [ -e "$S/$l" ] || fail "broken link: $l"; done
for f in "$S"/scripts/*.sh scripts/*.sh; do sh -n "$f" || fail "syntax: $f"; done
for f in "$S"/scripts/launch-*.sh "$S"/scripts/brief.sh "$S"/scripts/watch-stage.sh "$S"/scripts/preflight.sh; do
  [ -x "$f" ] || fail "not executable: $f"
done
for r in ideator planner implementer reviewer fix; do
  out=$("$S/scripts/brief.sh" "$r" 20260101-0000-test)
  [ "$(printf '%s\n' "$out" | wc -l)" -eq 1 ] || fail "brief $r is not one line"
  printf '%s' "$out" | grep -q 'pairmux report' || fail "brief $r lacks pairmux report"
done
"$S/scripts/brief.sh" clarify 20260101-0000-test "why?" | grep -q 'ANSWER:' || fail "clarify brief"
if "$S/scripts/brief.sh" planner ../escape >/dev/null 2>&1; then fail "brief accepted a path as run id"; fi
if command -v shellcheck >/dev/null 2>&1; then shellcheck -x -e SC1091 "$S"/scripts/*.sh scripts/*.sh; fi
echo "validate: ok (description ${#desc} chars, SKILL.md $lines lines)"
