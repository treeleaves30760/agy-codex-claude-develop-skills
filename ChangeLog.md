# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- `agy-codex-claude-develop` skill: orchestrates agy (ideation) → `alc claude --codex` (planning,
  optional review) → Claude Code Opus 5.5 medium (implementation) in pairmux program terminals,
  with file hand-offs under `.acc/<run>/`, `pairmux report` as the only upward channel, and human
  gates after ideation and planning.
- Launchers that pin model/effort, strip model-redirecting environment variables and pre-approve
  only `pairmux report` (plus the planner's own `.acc/` files).
- `watch-stage.sh`: sliced `wait --note` plus a rendered-screen check, because agent TUIs keep
  permission dialogs `running` and split their text in the journal.
- Model defaults the user can override per run: ideator `gemini-4-neon-high` (Gemini 4 Neon or
  Carbon only), planner `gpt-6.2-astra` at `max`, implementer `claude-opus-5-5` at `medium`; the
  orchestrator asks once at the start, and `preflight.sh` checks the chosen ids exist.
- `scripts/install.sh`: one-line `curl … | sh` install to every detected agent (Claude Code, Codex,
  Antigravity) by default, or one agent with `-t`.
- Install with `npx skills add treeleaves30760/agy-codex-claude-develop-skills` (all three agents with
  `-a claude-code -a codex -a antigravity`, or one), the one-line shell installer, or a git clone.
- Promo images (`assets/promo/`: 1200×675, 1080×1350, 1280×640 social preview) rendered from
  `promo.html` by `render.sh`; README hero image, English summary and FAQ.
- KohakuTerrarium support: a KohakuTerrarium creature can be the orchestrator (it discovers the skill
  in `~/.claude/skills` / `~/.agents/skills`; verified with KohakuTerrarium 2.2.4 + kt-biome 4.1.0),
  and `scripts/install.sh -t kohakuterrarium` installs to `~/.kohakuterrarium/skills/`.
- English `README.md` and Traditional Chinese `README.zh-TW.md`.
- `preflight.sh`, `brief.sh`, `scripts/validate.sh`, CI.
