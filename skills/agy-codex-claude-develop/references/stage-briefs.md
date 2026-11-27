# Stage briefs and the artifact contract

Every hand-off is a file under `.acc/<run>/` in the target repository plus one `pairmux report`.
`scripts/brief.sh <role> <run> [text]` prints the exact one-line message to `send`; keep briefs on
one line (a multi-line paste can submit a TUI prompt early).

## Files

| file | written by | must contain |
|------|------------|--------------|
| `00-brief.md` | orchestrator | goal, context, constraints, non-goals, acceptance criteria, gates; later "Chosen idea" |
| `01-ideas.md` | ideator (agy) | problem restatement, 3–5 approaches (how, result, S/M/L effort, risks, failure modes), comparison table, recommendation, open questions |
| `02-plan.md` | planner (GPT) | Goal, Non-goals, Design, numbered Steps (files + change + verification), Tests (exact commands), Acceptance checks, Risks and rollback, Clarifications |
| `03-implementation.md` | implementer (Opus) | steps done with files, deviations and why, test commands with results, known gaps; "Review fixes" appended per round |
| `04-review.md` | planner as reviewer | findings tagged `BLOCKING`/`NIT` with file:line and fix; verdict `APPROVE` or `CHANGES-REQUESTED` |

Every agent-written file ends with the exact line `<!-- acc:done -->`. A file without it is
incomplete even if a report arrived (`tail -n1 .acc/$RUN/02-plan.md`).

## 00-brief.md template

```markdown
# <title>
Run: <run id> · Repo: <path> · Requested: <date>

## Goal
<what the user wants, in their words, then one sentence of your own>

## Context
<relevant files, stack, prior decisions; links>

## Constraints / Non-goals
- ...

## Acceptance criteria
- <observable check 1>

## Gates
Gate 1 (pick idea): on · Gate 2 (approve plan): on · Review: on

## Chosen idea
<filled after gate 1: option name + any user adjustments>
```

## Report prefixes

| prefix | from | meaning |
|--------|------|---------|
| `IDEAS:` | ideator | `01-ideas.md` ready |
| `PLAN:` | planner | `02-plan.md` ready |
| `QUESTION:` | implementer | blocked on ambiguity; relay to planner (`brief.sh clarify`) |
| `ANSWER:` | planner | answer appended to Clarifications; send it to the implementer verbatim |
| `DONE:` | implementer | implementation (or fix round) finished |
| `REVIEW:` | planner | `04-review.md` ready with verdict |

A report without a known prefix is still a report: read the screen (`pairmux peek <name> --screen`)
and the artifact before deciding.

## Feedback rounds

- Ideas not good enough: `pairmux send ideate --text "Feedback from the human: <…>. Revise $d/01-ideas.md (keep the done marker last) and report again." --enter`.
- Plan gaps: same pattern to `plan`, naming the missing sections concretely.
- The human edited `02-plan.md` themselves at gate 2: tell the implementer the plan file is
  authoritative as it stands now.
