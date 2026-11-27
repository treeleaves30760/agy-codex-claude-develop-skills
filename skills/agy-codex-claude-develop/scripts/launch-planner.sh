#!/bin/sh
# Stage 2 — Planner/Reviewer: GPT (Codex login) inside Claude Code through alc's bridge.
# ACC_PLANNER_MODEL: default gpt-6.2-astra (list: alc models).
# ACC_PLANNER_EFFORT: default max (low|medium|high|xhigh|max|ultra, per model).
set -eu
. "$(dirname "$0")/_env.sh"
ROLE="You are the PLANNER/REVIEWER in an agy-codex-claude pipeline run by an orchestrator through pairmux. \
Never edit source code. Only write the .acc/<run>/ file your brief names. Finish every task by running: \
pairmux report \"<one-line outcome>\" and then stop."
set -- --codex --model "${ACC_PLANNER_MODEL:-gpt-6.2-astra}" --effort "${ACC_PLANNER_EFFORT:-max}"
# Pre-approve only what the brief needs: its own .acc/ file, the report call, and read-only
# inspection (observed: a planner otherwise asks for every git diff / rg / ls).
exec alc claude "$@" --append-system-prompt "$ROLE" \
  --allowedTools "Bash(pairmux report *)" "Write(./.acc/**)" "Edit(./.acc/**)" \
  "Bash(git status *)" "Bash(git diff *)" "Bash(git log *)" "Bash(git show *)" "Bash(git ls-files *)" \
  "Bash(rg *)" "Bash(ls *)" "Bash(pwd)" "Bash(wc *)" "Bash(head *)" "Bash(tail *)" "Bash(python3 --version)"
