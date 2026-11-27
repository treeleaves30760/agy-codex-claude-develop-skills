---
name: agy-codex-claude-develop
description: >-
  Three-stage development pipeline driven through pairmux terminals: Antigravity CLI (agy) on Gemini 4
  Neon/Carbon brainstorms ideas, GPT-6.2-Astra (max effort) running inside Claude Code via alc
  (`alc claude --codex`) turns the chosen idea into an implementation plan, and Claude Code on Opus 5.5 at medium effort implements it, with
  an optional plan-conformance review by the planner. Each tool is the official interactive CLI under
  the user's own login, in its own pairmux terminal the human can attach to and take over; stages hand
  off through files in .acc/<run>/ and `pairmux report`, with human gates after ideation and planning.
  Use when the user asks for the agy → Codex → Claude pipeline, "agy-codex-claude", "ideate with agy,
  plan with GPT, build with Opus", or 「用 agy 發想、GPT 規劃、Claude 開發」.
---

# agy → Codex → Claude: idea, plan, build over pairmux

You are the **orchestrator**. You do not ideate, plan or implement yourself: you launch three role
agents in pairmux terminals, give each a precise brief, gate hand-offs with the human, and relay
between stages. Know the pairmux basics first (pairmux skill or `pairmux help`).

| stage | role | pairmux terminal runs | writes |
|-------|------|-----------------------|--------|
| 1 | **Ideator** | `agy --model gemini-4-neon-high` (Gemini 4 Neon or Carbon) | `.acc/<run>/01-ideas.md` |
| 2 | **Planner** | `alc claude --codex --model gpt-6.2-astra --effort max` | `.acc/<run>/02-plan.md` |
| 3 | **Implementer** | `claude --model claude-opus-5-5 --effort medium` | code + `.acc/<run>/03-implementation.md` |
| 4 (opt.) | **Reviewer** = Planner | same `plan` terminal | `.acc/<run>/04-review.md` |

The agents never drive each other: every cross-stage message goes through you (files + `pairmux
send`); results come back only via `pairmux report`. `S=<skill-dir>/scripts` below.

## Iron rules

1. **Launch only with `$S/launch-*.sh`.** They pin model and effort, pre-approve only the report
   call (and the planner's own `.acc/` file), and unset inherited `ANTHROPIC_BASE_URL`,
   `ANTHROPIC_MODEL`, … that would silently swap the model (e.g. when you run under `alc`).
   Then **verify the model on screen** with `pairmux peek <name> --screen` before sending work.
2. **Official CLIs, the user's own logins, interactive use.** Never read, copy or print tokens,
   never call provider APIs directly, never automate a login. Login or credential screens go to
   the human: `pairmux wait <name> --human --notify`.
3. **Human gates are on by default:** after stage 1 (the user picks an idea) and after stage 2 (the
   user approves the plan). Skip a gate only if the user said so for this run.
4. **One writer.** Only the implementer edits source. Never run two stages on one tree at once.
5. **Dialogs: answer within the brief, once.** Trust dialog for the repo the user named → yes.
   Permission for the agent's own `.acc/<run>/` file, `pairmux report`, read-only commands, or
   (implementer) the plan's build/test commands → yes. Anything else — deleting outside the plan,
   `git push`, global installs, network writes, paths outside the repo — ask the human.
6. **Verify, don't relay.** A report is a pointer: read the artifact, check it ends with
   `<!-- acc:done -->`, run the tests yourself before telling the user it works.
7. **Bounded loops:** ≤3 relayed questions per stage, ≤2 review→fix rounds; then ask the human.

## Waiting on a stage

```bash
$S/watch-stage.sh <name> 540     # keep under your shell tool's timeout; repeat on TIMEOUT
```

| result | do |
|--------|----|
| `REPORT <text>` (exit 0) | read the named artifact; continue |
| `PROMPT` + screen (exit 3) | answer per rule 5 with `pairmux send` (see [waiting.md](references/waiting.md)), watch again |
| `TIMEOUT` + screen (exit 4) | still working → watch again; stalled → see troubleshooting |
| `DEAD` (exit 5) | read `pairmux log <name>`; relaunch only with the user's OK |

A report stays pending until your next `send` to that terminal: always send before watching again.

## Procedure

**0. Prepare.** Confirm the models with the user unless they already named them — one question,
defaults first: ideator `gemini-4-neon-high` (or another `gemini-4-neon-*` / `gemini-4-carbon-*`),
planner `gpt-6.2-astra` at `max` (any model in `alc models`), implementer `claude-opus-5-5` at
`medium`. Apply choices as `env ACC_…=… $S/launch-….sh` in each `--cmd` and record them in the
brief. Then run `env ACC_…=… $S/preflight.sh` with the same choices (stop on FAIL; never install
or log in for the user). Pick
`RUN=<yyyymmdd-hhmm>-<slug>`, `mkdir -p .acc/$RUN` in the target repo, and write
`.acc/$RUN/00-brief.md` (template in [stage-briefs.md](references/stage-briefs.md)): goal,
constraints, non-goals, acceptance criteria, gates. Offer to add `.acc/` to `.gitignore`.

**1. Ideate.**
```bash
pairmux new --name ideate --cwd "$REPO" --cmd "$S/launch-ideator.sh"
pairmux peek ideate --screen          # trust dialog? login? banner model = Gemini 4 Neon/Carbon
pairmux send ideate --text "$($S/brief.sh ideator $RUN)" --enter
$S/watch-stage.sh ideate 540
```
Summarise `01-ideas.md` for the user. **Gate 1:** they pick an option (record it under
"Chosen idea" in `00-brief.md`) or give feedback (`send` it, watch again). Then `pairmux kill ideate`.

**2. Plan.**
```bash
pairmux new --name plan --cwd "$REPO" --cmd "$S/launch-planner.sh"
pairmux peek plan --screen            # banner must read "GPT-6.2-Astra with max effort" (or the chosen one)
pairmux send plan --text "$($S/brief.sh planner $RUN)" --enter
$S/watch-stage.sh plan 540
```
Check `02-plan.md` has numbered steps with files and verification, test commands, acceptance checks
and risks; send gaps back once. **Gate 2:** the user approves or edits. Keep `plan` running.

**3. Implement.**
```bash
pairmux new --name build --cwd "$REPO" --cmd "$S/launch-implementer.sh"
pairmux peek build --screen           # banner must read "Opus 5.5 with medium effort"
pairmux send build --text "$($S/brief.sh implementer $RUN)" --enter
$S/watch-stage.sh build 540
```
`REPORT QUESTION: …` → `send plan` the `brief.sh clarify $RUN "<question>"` line, watch `plan`,
then `send build` the `ANSWER: …` text and watch `build` again. `REPORT DONE: …` → read
`03-implementation.md`, `git diff --stat`, and run the plan's tests yourself.

**4. Review** (default on unless the plan is trivial).
```bash
pairmux send plan --text "$($S/brief.sh reviewer $RUN)" --enter
$S/watch-stage.sh plan 540
```
`CHANGES-REQUESTED` → `send build` `brief.sh fix $RUN`, watch, review again (≤2 rounds).

**5. Hand back.** Tell the user: what was built, the test evidence *you* ran, open NITs, the
`.acc/$RUN/` paths, and that `plan`/`build` are still attachable (`pairmux attach build`). Kill them
only when the user is done — killing loses the agent's context. Never commit or push unasked.

## Go deeper

- [references/stage-briefs.md](references/stage-briefs.md) — brief template, what each role is told, artifact contract.
- [references/launch.md](references/launch.md) — launchers, model/effort overrides, env hygiene, model check.
- [references/waiting.md](references/waiting.md) — dialogs per tool and the keys that answer them; human takeover.
- [references/troubleshooting.md](references/troubleshooting.md) — wrong model, stall, no report, replayed note.
