#!/bin/sh
# Stage 3 — Implementer: Claude Code on Opus 5.5 at medium effort, Anthropic login, clean env.
# Overrides: ACC_IMPL_MODEL (default claude-opus-5-5), ACC_IMPL_EFFORT (default medium).
set -eu
. "$(dirname "$0")/_env.sh"
ROLE="You are the IMPLEMENTER in an agy-codex-claude pipeline run by an orchestrator through pairmux. \
Follow the approved plan file you are given. If something is ambiguous, do not guess: run \
pairmux report \"QUESTION: <question>\" and stop. When finished run pairmux report \"DONE: <outcome>\" and stop."
exec claude --model "${ACC_IMPL_MODEL:-claude-opus-5-5}" --effort "${ACC_IMPL_EFFORT:-medium}" \
  --append-system-prompt "$ROLE" --allowedTools "Bash(pairmux report *)"
