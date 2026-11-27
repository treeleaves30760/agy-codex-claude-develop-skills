# Waiting, dialogs and human takeover

## Why `watch-stage.sh` and not a bare `pairmux wait`

Observed with agy 1.5.18 and Claude Code 2.1.332 in pairmux 1.6.0:

- A permission or trust dialog keeps the pane **`running`** (TUIs redraw their status line), so
  `wait --idle` never fires on it.
- Redraws split the dialog text with cursor movement in the journal, so `wait --pattern` and
  `log --grep` do not find "Do you want to proceed?". Only `peek --screen` shows it.
- `wait --note` returns when the agent runs `pairmux report` — reliable — but cannot see a dialog.

`watch-stage.sh` therefore blocks on `wait --note` in 45 s slices and checks the rendered screen
between slices. It is an event wait with a periodic screen check, not a sleep loop.

## Answering dialogs

Read the screen tail `watch-stage.sh` printed, decide by the iron rules, answer **once**, watch again.

| dialog | tool | keys | allowed when |
|--------|------|------|--------------|
| "Do you trust the contents of this project?" (`> Yes` preselected) | agy | `--key Enter` | the repo the user named |
| "Is this a project you … trust?" (`❯ No, exit` preselected) | Claude Code | `--key Down --key Enter` | the repo the user named |
| "Run this command?" for `pairmux report` | agy | `--key Down --key Enter` (option 2: allow `pairmux` for this conversation) | always |
| "Do you want to proceed?" Bash command | Claude Code | `--key Enter` (1. Yes) | read-only, or plan's build/test command (implementer) |
| "Do you want to make this edit / create …" | Claude Code | `--key Enter` | the agent's own `.acc/<run>/` file; source files only for the implementer |
| anything else, or unsure | any | — | ask the human |

Always `peek --screen` right before sending keys: option order differs per dialog, and the
preselected item may change between versions. Never pick "switch to auto mode" or "don't ask
again" for broad patterns on the user's behalf; the one exception is agy's `pairmux` allowance.

## Human takeover

- Login, credential, MFA, payment or quota dialogs: `pairmux wait <name> --human --notify` and tell
  the user "attach with `pairmux attach <name>`, finish, then detach". Do not inspect the screen
  span the human typed into.
- The user can attach to any stage at any time (`pairmux attach plan`, or `pairmux tui`). If they
  say they changed something, `peek --screen` before sending anything new.
- When the user wants to talk to a role agent directly, step back; resume with `watch-stage.sh`
  only when they hand back.
