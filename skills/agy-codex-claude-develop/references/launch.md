# Launchers, models and environment hygiene

All three agents start through `scripts/launch-*.sh` as pairmux **program terminals**
(`pairmux new --name <n> --cwd <repo> --cmd "<script>"`). Drive them with `send`/`peek`/
`watch-stage.sh`, never `run` or `wait --done`.

| script | runs | default | user may pick |
|--------|------|---------|---------------|
| `launch-ideator.sh` | `agy` | `gemini-4-neon-high` | `ACC_AGY_MODEL`: `gemini-4-neon-{low,medium,high,xhigh}` or `gemini-4-carbon-{low,medium,high}` (the launcher refuses anything else); `ACC_AGY_EFFORT` optional |
| `launch-planner.sh` | `alc claude --codex` | `gpt-6.2-astra`, effort `max` | `ACC_PLANNER_MODEL` (any id from `alc models`), `ACC_PLANNER_EFFORT` (`low`…`max`, `ultra` where offered) |
| `launch-implementer.sh` | `claude` | `claude-opus-5-5`, effort `medium` | `ACC_IMPL_MODEL`, `ACC_IMPL_EFFORT` |

Ask the user once at the start (stage 0) which models to use, showing these defaults; a user who
already named models in the request has chosen. Pass choices in the `--cmd` itself so they reach the
pane, and give `preflight.sh` the same variables so it checks the ids exist:

```bash
env ACC_AGY_MODEL=gemini-4-carbon-high ACC_PLANNER_EFFORT=xhigh $S/preflight.sh
pairmux new --name ideate --cwd "$REPO" --cmd "env ACC_AGY_MODEL=gemini-4-carbon-high $S/launch-ideator.sh"
```

## What the launchers do

- Source `_env.sh`, which unsets variables that redirect a Claude Code child to another endpoint,
  model or parent session: `ANTHROPIC_BASE_URL`, `ANTHROPIC_MODEL`, `ANTHROPIC_AUTH_TOKEN`,
  `ANTHROPIC_DEFAULT_*_MODEL`, `ANTHROPIC_SMALL_FAST_MODEL`, `CLAUDE_CODE_USE_{BEDROCK,VERTEX,FOUNDRY}`,
  and the parent's `CLAUDECODE` / `CLAUDE_CODE_*` session variables. `ANTHROPIC_API_KEY` and
  `OPENAI_API_KEY` are left alone: they are the user's own choice of auth.
- Add a role reminder with `--append-system-prompt` (planner, implementer) so the role survives
  long sessions and compaction.
- Pre-approve the minimum: `Bash(pairmux report *)` for both Claude-based roles; for the planner
  also `Write/Edit(./.acc/**)` and read-only inspection (`git status/diff/log/show/ls-files`, `rg`,
  `ls`, `head`, `tail`, `wc`). Everything else still asks, and you answer per the iron rules (a
  reviewer running the plan's own test commands is fine).

agy has no flag for per-command allow rules; its first `pairmux report` asks for permission
(agy's sandbox blocks the pairmux socket, so it asks to run outside the sandbox). Choose the option
"always allow in this conversation for commands that start with 'pairmux'" once.

## Verify the model on screen (every launch)

`pairmux peek <name> --screen` and look at the banner / status line:

| role | expected (observed with agy 1.5.18, Claude Code 2.1.332, alc bridge) |
|------|------|
| ideator | agy banner third line and footer = `Gemini 4 Neon (High)` / `Gemini 4 Carbon (…)`; a Claude name there means `--model` was not applied |
| planner | `GPT-6.2-Astra with max effort` and footer `GPT-6.2-Astra · max` (or the chosen model/effort) |
| implementer | `Opus 5.5 with medium effort` and footer `Opus 5.5 · medium` |

If the implementer shows anything else (e.g. `Sonnet`, a GPT name, or "API Usage Billing" when the
user expected their Claude subscription), stop: `pairmux kill build`, find the cause (see
troubleshooting), relaunch. Never continue a stage on the wrong model.

## Why these tools and not their APIs

Each stage is the vendor's own interactive CLI, under the login the user already has for it,
used by one person on their own machine — the same thing the user would do by hand in three
terminal tabs. pairmux only types into and reads those terminals, and the human can `pairmux attach`
any of them at any time. Keep it that way: no token extraction, no shared accounts, no headless
scraping of a subscription login, and respect each provider's usage limits.
