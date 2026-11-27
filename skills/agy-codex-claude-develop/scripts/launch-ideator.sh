#!/bin/sh
# Stage 1 — Ideator: Antigravity CLI (agy) on a Gemini model, interactive, user's own Google login.
# ACC_AGY_MODEL: default gemini-4-neon-high; Gemini 4 Neon or Carbon are the supported choices
#   (gemini-4-neon-{low,medium,high,xhigh}, gemini-4-carbon-{low,medium,high}; list: agy models).
# ACC_AGY_EFFORT: optional (low|medium|high|xhigh|max); the model id already carries a level.
set -eu
. "$(dirname "$0")/_env.sh"
model=${ACC_AGY_MODEL:-gemini-4-neon-high}
case "$model" in
  gemini-4-neon-*|gemini-4-carbon-*) ;;
  *) echo "launch-ideator: ACC_AGY_MODEL must be a Gemini 4 Neon or Carbon model, got '$model'" >&2; exit 2 ;;
esac
set -- --model "$model"
[ -n "${ACC_AGY_EFFORT:-}" ] && set -- "$@" --effort "$ACC_AGY_EFFORT"
exec agy "$@"
