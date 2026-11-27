#!/bin/sh
# Prints the one-line brief the orchestrator sends to a role agent with
#   pairmux send <name> --text "$(brief.sh <role> <run> [extra])" --enter
# One line on purpose: multi-line paste into a TUI can submit early.
# Roles: ideator planner implementer reviewer clarify fix
set -eu
[ $# -ge 2 ] || { echo "usage: brief.sh <ideator|planner|implementer|reviewer|clarify|fix> <run> [text]" >&2; exit 2; }
role=$1 run=$2 extra=${3:-}
d=".acc/$run"
case "$run" in */*|.*|'') echo "brief.sh: run id must be a plain name" >&2; exit 2;; esac
end="End the file with the exact line <!-- acc:done -->. Then run the shell command: pairmux report"
case "$role" in
ideator) printf '%s\n' "You are the IDEATOR (stage 1 of 3) in a pipeline an orchestrator drives through pairmux. Read $d/00-brief.md and explore the repository read-only. Do not edit any file except $d/01-ideas.md. Write $d/01-ideas.md with: a one-paragraph restatement of the problem; 3 to 5 distinct approaches, each with summary, how it works, user-visible result, effort (S/M/L), main risks, and what would make it fail; a comparison table; your recommendation with reasons; open questions for the human. $end \"IDEAS: $d/01-ideas.md - recommended: OPTION\" (replace OPTION with a few words, no angle brackets) and stop." ;;
planner) printf '%s\n' "Stage 2 of 3: read $d/00-brief.md (the human's chosen idea is at its end) and $d/01-ideas.md, then study the repository read-only. Do not edit source. Write $d/02-plan.md with sections: Goal; Non-goals; Design (key decisions and why); Steps (numbered, each with files to create/modify, what changes, and how to verify it); Tests to add or run (exact commands); Acceptance checks (observable, from the brief); Risks and rollback; Clarifications (leave empty). Make every step small enough for one focused commit and concrete enough that another engineer can follow it without guessing. $end \"PLAN: $d/02-plan.md - N steps\" (replace N) and stop." ;;
implementer) printf '%s\n' "Stage 3 of 3: implement the approved plan $d/02-plan.md (context: $d/00-brief.md). Follow the steps in order; do not widen scope; run each step's verification and the plan's test commands. If the plan is ambiguous or wrong, do not guess: run pairmux report \"QUESTION: TEXT\" (TEXT = one question) and stop; the answer will arrive in this chat. Do not commit, push, or install global packages unless the plan says so. When finished write $d/03-implementation.md with: steps done (with files), deviations from the plan and why, test commands run with their results, known gaps. $end \"DONE: $d/03-implementation.md - OUTCOME\" (replace OUTCOME with one line) and stop." ;;
reviewer) printf '%s\n' "Review stage: compare the working tree (git diff and new files) against $d/02-plan.md and $d/03-implementation.md. Do not edit source. Write $d/04-review.md listing findings, each tagged BLOCKING (plan step missing or wrong, failing or missing test, correctness or security bug) or NIT, with file:line and a concrete fix; end with a verdict line APPROVE or CHANGES-REQUESTED. $end \"REVIEW: $d/04-review.md - VERDICT, N blocking\" (VERDICT is APPROVE or CHANGES-REQUESTED) and stop." ;;
clarify) [ -n "$extra" ] || { echo "brief.sh clarify needs the question text" >&2; exit 2; }
  printf '%s\n' "The implementer asks: $extra -- Answer it consistently with $d/02-plan.md: append the question and your answer under the Clarifications section of $d/02-plan.md (edit nothing else), then run the shell command: pairmux report \"ANSWER: TEXT\" (TEXT = the answer in one line) and stop." ;;
fix) printf '%s\n' "Review round: read $d/04-review.md and fix every BLOCKING finding (NITs only if trivial). Re-run the plan's tests, append a 'Review fixes' section to $d/03-implementation.md (keep the done marker as the last line), then run the shell command: pairmux report \"DONE: fixes applied - OUTCOME\" (replace OUTCOME with one line) and stop." ;;
*) echo "brief.sh: unknown role $role" >&2; exit 2 ;;
esac
