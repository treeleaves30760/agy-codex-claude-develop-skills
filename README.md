# agy-codex-claude-develop: ideate with Gemini, plan with GPT, build with Claude

**English** · [繁體中文](README.zh-TW.md)

![Ideate with Gemini, plan with GPT, build with Claude, orchestrated through pairmux](assets/promo/og-1280x640.png)

[![CI](https://github.com/treeleaves30760/agy-codex-claude-develop-skills/actions/workflows/ci.yml/badge.svg)](https://github.com/treeleaves30760/agy-codex-claude-develop-skills/actions/workflows/ci.yml)
![License: MIT](https://img.shields.io/badge/license-MIT-blue)
![Agent Skill](https://img.shields.io/badge/Agent%20Skill-SKILL.md-8b5cf6)
![Works with KohakuTerrarium](https://img.shields.io/badge/works%20with-KohakuTerrarium-2ea44f)

An open-source [Agent Skill](https://agentskills.io) (`SKILL.md`) for **multi-agent software development**.
Three coding agents hand one feature down the line, each in its own real terminal opened by
[pairmux](https://pairmux.treeleaves30760.com):

1. **Antigravity CLI (Gemini 4 Neon/Carbon)** brainstorms the approaches.
2. **GPT‑6.2‑Astra** (through `alc claude --codex`) writes the implementation plan and later reviews the diff.
3. **Claude Code on Opus 5.5** implements the plan and runs the tests.

You pick an idea and approve the plan. You can also attach to any of the three terminals and take
over at any moment. The orchestrator can be Claude Code, Codex CLI, Antigravity, or a
[KohakuTerrarium](#use-it-from-kohakuterrarium) creature.

## Quick start

### 1. Install the skill

Choose one method. By default each one installs the skill for **every agent** it finds; you can also
name a single agent.

**A. npx skills** ([vercel-labs/skills](https://github.com/vercel-labs/skills), needs Node.js)

```bash
# All: Claude Code + Codex + Antigravity (KohakuTerrarium reads the same folders)
npx skills add treeleaves30760/agy-codex-claude-develop-skills -g -a claude-code -a codex -a antigravity -y

# Just one (or codex / antigravity)
npx skills add treeleaves30760/agy-codex-claude-develop-skills -g -a claude-code -y
```

Flags: `-g` installs for your user instead of only the current project, `--copy` copies the files
instead of symlinking them, and `--all` targets every agent that npx skills supports.

**B. One-line shell installer** (no Node.js needed)

```bash
# All detected agents
curl -fsSL https://raw.githubusercontent.com/treeleaves30760/agy-codex-claude-develop-skills/main/scripts/install.sh | sh

# Just one: claude-code / codex / agy / kohakuterrarium
curl -fsSL https://raw.githubusercontent.com/treeleaves30760/agy-codex-claude-develop-skills/main/scripts/install.sh | sh -s -- -t claude-code
```

**C. git clone** (to track main or hack on the skill)

```bash
git clone https://github.com/treeleaves30760/agy-codex-claude-develop-skills
cd agy-codex-claude-develop-skills
scripts/install.sh            # all; -t <agent> for one; --link to symlink this checkout
```

| agent | install location |
|-------|------------------|
| Claude Code | `~/.claude/skills/agy-codex-claude-develop/` |
| Codex CLI | `~/.agents/skills/agy-codex-claude-develop/` |
| Antigravity (agy) | `~/.gemini/config/skills/agy-codex-claude-develop/` |
| KohakuTerrarium | reads `~/.claude/skills` and `~/.agents/skills` directly; `-t kohakuterrarium` installs to `~/.kohakuterrarium/skills/` |

We also recommend installing pairmux's own skill so the orchestrator knows how to use pairmux:
`npx skills add treeleaves30760/pairmux-skills -g -a claude-code -a codex -a antigravity -y`
(or `pairmux skill install -t all`).

### 2. Check your tools

```bash
~/.claude/skills/agy-codex-claude-develop/scripts/preflight.sh   # checks only; never installs or logs in
```

You need:
- pairmux ≥ 1.6.0 (`uv tool install pairmux`)
- `agy`, signed in to Google
- `alc` with a Codex profile (`alc models` must list the GPT models)
- Claude Code with Opus 5.5 access
- git

### 3. Run it

Open your orchestrator agent in the project directory (for example `claude`) and say:

> Use agy-codex-claude-develop to add ○○ to this repo. Acceptance: △△.

To choose the models yourself, put them in the same request:

> Use agy-codex-claude-develop for ○○; ideate with gemini-4-carbon-high, plan with gpt-6.2-astra at xhigh.

If you name no models, the orchestrator asks you once before it starts and offers these defaults:

| stage | tool | default | your choices | output |
|-------|------|---------|--------------|--------|
| 1 ideate | Antigravity CLI `agy` | `gemini-4-neon-high` | `gemini-4-neon-{low,medium,high,xhigh}`, `gemini-4-carbon-{low,medium,high}` | `01-ideas.md`: 3–5 approaches, comparison, recommendation |
| 2 plan | `alc claude --codex` | `gpt-6.2-astra`, effort `max` | any model and effort in `alc models` | `02-plan.md`: steps, files, test commands, acceptance, risks |
| 3 build | Claude Code | `claude-opus-5-5`, effort `medium` | any Claude model and effort | code + `03-implementation.md` |
| 4 review | the planner | on | can be turned off | `04-review.md`: BLOCKING/NIT findings, at most 2 fix rounds |

The launch scripts read your choices from environment variables: `ACC_AGY_MODEL`, `ACC_AGY_EFFORT`,
`ACC_PLANNER_MODEL`, `ACC_PLANNER_EFFORT`, `ACC_IMPL_MODEL` and `ACC_IMPL_EFFORT` (see
[launch.md](skills/agy-codex-claude-develop/references/launch.md)).

## How it works

```text
            you ── pick models, pick an idea, approve the plan; pairmux attach anytime
             │
      orchestrator (any agent with this skill: Claude Code, Codex, agy, a KohakuTerrarium creature)
       │ pairmux new / send / watch            ▲ pairmux report
  ┌────┼──────────────────────┬────────────────┘
  ▼    ▼                      ▼
ideate plan                   build
agy    alc claude --codex     claude (Opus 5.5, medium)
  └──── .acc/<run>/01-ideas.md → 02-plan.md → 03-implementation.md → 04-review.md
```

- **Official interactive CLIs, your own logins.** pairmux types into the three terminals and reads their
  screens for you, the same as working in three terminal tabs yourself. The skill forbids reading or
  copying tokens, calling provider APIs directly, and automating logins. Login and credential screens
  are handed back to you (`pairmux wait --human`).
- **Control flows down, results flow up.** The three agents never talk to each other. The orchestrator
  relays everything between them, and each agent reports back only with `pairmux report`.
- **Pinned and verified models.** The `launch-*.sh` scripts set the model, and they unset environment
  variables that would silently swap it, such as `ANTHROPIC_BASE_URL` and `ANTHROPIC_MODEL` inherited
  when you run inside `alc`. The orchestrator checks the model in each agent's banner before it sends
  any work.
- **Files are the hand-off.** Every artifact ends with `<!-- acc:done -->`. A report only points to the
  file; the orchestrator reads it and runs the tests itself.
- **Limits.** The human gates are on by default. Only the implementer edits source code, and the
  number of question rounds and fix rounds is capped.

## Use it from KohakuTerrarium

[**KohakuTerrarium**](https://github.com/Kohaku-Lab/KohakuTerrarium) (生態瓶, "the terrarium") is a
framework for building and composing agents, called *creatures*. It comes with a CLI, a TUI, a web
dashboard, and a desktop app. This skill lets a KohakuTerrarium creature act as the orchestrator, so
you can keep using the coding agents you already know (Claude Code, Codex, Antigravity) inside a
terrarium workflow. Each of those agents keeps its own native TUI in a pairmux terminal that you can
watch or take over.

```bash
uv tool install kohakuterrarium        # or: pip install kohakuterrarium
kt install @kt-biome                   # official creature pack
kt run @kt-biome/creatures/swe --llm codex/gpt-6.1-sol
# then: "Use agy-codex-claude-develop to add ○○ to this repo."
```

- **Nothing extra to install.** KohakuTerrarium discovers skills in `~/.claude/skills`, `~/.agents/skills`,
  `~/.kohakuterrarium/skills` and the project's `.kt/skills`.
- **Tested** with KohakuTerrarium 2.2.4 and kt-biome 4.1.0. The `swe` creature ran `preflight.sh`,
  opened Claude Code in a pairmux terminal, read "Opus 5.5 with medium effort" from its banner, and
  closed it again.
- **Who it's for.** If you like KohakuTerrarium's orchestration but prefer the classic TUIs for the
  actual coding, the creature plans the work and the agents you already trust write the code. You can
  run `pairmux attach build` (or open `pairmux tui`) at any time.
- **Shell timeouts.** Give the creature's `bash` tool a timeout longer than the `watch-stage.sh` budget,
  or ask it to watch in shorter slices.
- **Driving KohakuTerrarium itself through pairmux.** If you run `kt` inside pairmux, send the text and
  the Enter key in separate calls: `pairmux send kt --text "…"`, then `pairmux send kt --key Enter`.

## Observed behaviour

Tested with pairmux 1.6.0, agy 1.5.18 and Claude Code 2.1.332.

- **Waiting.** While an agent TUI shows a permission or trust dialog, pairmux does not report it as idle.
  The redraws also split the dialog text, so `--pattern` can't match it. The skill therefore waits with
  `scripts/watch-stage.sh`, which blocks on `wait --note` in slices and checks `peek --screen` between
  them.
- **Repeated reports.** A `pairmux report` note stays unread until the orchestrator's next `send` to that
  terminal. Send the next instruction before watching again, or you will get the same report twice.
- **agy permission prompt.** agy's sandbox blocks the pairmux socket, so agy asks before its first
  `pairmux report`. Choose "allow commands starting with `pairmux` for this conversation".

## FAQ

**How is this different from one agent doing everything?** Models from three different vendors each do
what they are best at, and they check each other's work. In testing, GPT's review caught a Unicode
case-folding bug in Claude's diff, which was sent back and fixed. Every step leaves a file, so a run
can be traced and repeated.

**Does this break any terms of service?** The skill uses each vendor's official CLI, interactively, with
your own login, on your own machine. That is the same as you working in three terminal tabs. It does
not extract tokens, call APIs directly, or share accounts. Check and follow each provider's terms and
usage limits yourself.

**Do I need all three tools?** Yes. `preflight.sh` tells you exactly what is missing. You can swap the
models, but each stage keeps its tool.

**Which orchestrators are supported?** Any agent that reads `SKILL.md` and can run shell commands. The
skill is tested with Claude Code and KohakuTerrarium as the orchestrator.

## Development

```bash
scripts/install.sh --link    # symlink install; edits take effect immediately
assets/promo/render.sh       # re-render the promo images (needs Google Chrome)
scripts/validate.sh          # frontmatter, description ≤1024 chars, SKILL.md ≤220 lines, links, shell syntax, briefs
```

## License

MIT
