#!/bin/sh
# Install the agy-codex-claude-develop skill.
#
#   curl -fsSL https://raw.githubusercontent.com/treeleaves30760/agy-codex-claude-develop-skills/main/scripts/install.sh | sh
#   curl -fsSL …/install.sh | sh -s -- -t claude-code     # only one agent
#   scripts/install.sh [-t all|claude-code|codex|agy|kohakuterrarium] [--link] [--ref REF] [--dry-run]
#
# Default target is all: every agent below whose home directory exists (~/.claude, ~/.codex or
# ~/.agents, ~/.gemini). -t names one agent and installs there even if it is not detected yet.
#   claude-code → ~/.claude/skills/        codex → ~/.agents/skills/
#   agy         → ~/.gemini/config/skills/  kohakuterrarium (kt) → ~/.kohakuterrarium/skills/
# KohakuTerrarium also reads ~/.claude/skills and ~/.agents/skills, so `all` adds its own copy
# only when neither of those was installed.
# --link symlinks this checkout instead of copying (for development; needs a local clone).
set -eu
NAME=agy-codex-claude-develop
REPO=treeleaves30760/agy-codex-claude-develop-skills
target=all link=0 dry=0 ref=main

usage() { sed -n '2,14p' "$0" 2>/dev/null | sed 's/^# \{0,1\}//'; }
while [ $# -gt 0 ]; do
  case "$1" in
    -t|--target) [ $# -ge 2 ] || { echo "install: $1 needs a value" >&2; exit 2; }; target=$2; shift 2 ;;
    --link) link=1; shift ;;
    --ref) [ $# -ge 2 ] || { echo "install: --ref needs a value" >&2; exit 2; }; ref=$2; shift 2 ;;
    --dry-run) dry=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "install: unknown argument: $1" >&2; exit 2 ;;
  esac
done

dir_for() {
  case "$1" in
    claude-code|claude) echo "$HOME/.claude/skills" ;;
    codex) echo "$HOME/.agents/skills" ;;
    agy|antigravity) echo "$HOME/.gemini/config/skills" ;;
    kohakuterrarium|kt) echo "$HOME/.kohakuterrarium/skills" ;;
    *) return 1 ;;
  esac
}
detected() {
  case "$1" in
    claude-code) [ -d "$HOME/.claude" ] ;;
    codex) [ -d "$HOME/.codex" ] || [ -d "$HOME/.agents" ] ;;
    agy) [ -d "$HOME/.gemini" ] ;;
    kohakuterrarium) [ -d "$HOME/.kohakuterrarium" ] ;;
  esac
}

case "$target" in
  all) targets=""
       for t in claude-code codex agy; do detected "$t" && targets="$targets $t"; done
       case "$targets" in *claude-code*|*codex*) ;; *) detected kohakuterrarium && targets="$targets kohakuterrarium" ;; esac
       [ -n "$targets" ] || { echo "install: no agent detected (~/.claude, ~/.codex, ~/.agents, ~/.gemini, ~/.kohakuterrarium); use -t <agent>" >&2; exit 1; } ;;
  *) dir_for "$target" >/dev/null || { echo "install: unknown target '$target' (all|claude-code|codex|agy|kohakuterrarium)" >&2; exit 2; }
     targets=$target ;;
esac

# Source: this checkout when run from a clone, otherwise a GitHub tarball of $ref.
here=$(cd "$(dirname "$0")" 2>/dev/null && pwd || true)
SRC=""
if [ -n "$here" ] && [ -f "$here/../skills/$NAME/SKILL.md" ]; then
  SRC=$(cd "$here/../skills/$NAME" && pwd)
else
  [ "$link" -eq 0 ] || { echo "install: --link needs a local clone" >&2; exit 2; }
  if [ "$dry" -eq 0 ]; then
    tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
    url="https://github.com/$REPO/archive/$ref.tar.gz"
    echo "downloading $url"
    curl -fsSL "$url" | tar -xz -C "$tmp"
    SRC=$(find "$tmp" -mindepth 3 -maxdepth 3 -type d -path "*/skills/$NAME" | head -n1)
    [ -n "$SRC" ] && [ -f "$SRC/SKILL.md" ] || { echo "install: $NAME not found in $url" >&2; exit 1; }
  fi
fi

for t in $targets; do
  base=$(dir_for "$t"); dest=$base/$NAME
  if [ "$dry" -eq 1 ]; then echo "would install $t → $dest ($([ "$link" -eq 1 ] && echo link || echo copy))"; continue; fi
  mkdir -p "$base"
  rm -rf "$dest"
  if [ "$link" -eq 1 ]; then ln -s "$SRC" "$dest"; else cp -R "$SRC" "$dest"; fi
  chmod +x "$dest"/scripts/*.sh 2>/dev/null || true
  echo "installed $t → $dest"
done
[ "$dry" -eq 1 ] || cat <<'EOF'

Next: in your project, start your agent (e.g. `claude`) and say
  "Use agy-codex-claude-develop to <what you want built>."
Check tools first: ~/.claude/skills/agy-codex-claude-develop/scripts/preflight.sh
EOF
