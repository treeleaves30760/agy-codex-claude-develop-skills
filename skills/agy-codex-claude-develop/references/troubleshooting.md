# Troubleshooting

**Implementer banner shows the wrong model** (Sonnet, a GPT name, "API Usage Billing").
The launcher was bypassed or something re-exports the variables. Check names only, never values:
`pairmux new --name envcheck --cwd "$REPO"; pairmux run envcheck "env | cut -d= -f1 | grep -E '^(ANTHROPIC|CLAUDE)'" --timeout 10s; pairmux kill envcheck`.
pairmux older than 1.6.0 on tmux leaks the tmux server's environment into panes: upgrade (ask the
user). A shell rc file exporting `ANTHROPIC_*` re-adds them inside the pane: the launchers run
`exec` without a login shell, so this only bites if the user changed `--cmd`.

**Ideator banner shows a Claude model.** agy fell back to its saved default: the launcher was
bypassed or `ACC_AGY_MODEL` was not passed inside `--cmd`. Kill and relaunch with the launcher.

**Planner shows Claude instead of GPT.** `alc models` fails or `alc` has no Codex profile:
`alc doctor` (the human may need to log in to Codex). Do not substitute another planner silently.

**`watch-stage.sh` returns the same REPORT twice.** You watched again without sending: a report
stays pending until the next `pairmux send` to that terminal. Send the next instruction first.

**No report, agent looks finished** (prompt is empty, artifact has the done marker). The agent
forgot `pairmux report`. Accept the artifact and `send` a reminder for the next task. If the
artifact lacks the marker, ask: `send <name> --text "Status? If finished, add the done marker and run pairmux report." --enter`.

**TIMEOUT repeatedly with an unchanged screen.** Look for a dialog the regex missed (answer it per
the rules) or an agent stuck on a long command. After ~3 unchanged slices, ask the user before
pressing `Escape` (`pairmux send <name> --key Escape`), which interrupts the agent's turn.

**Usage limit / quota screen.** Stop the pipeline and tell the user which stage hit it; do not
switch provider or model without their say-so.

**Agent edits source in stages 1/2/4.** Tell it to revert its own edit, check `git status`, and
report the incident to the user. Consider `ACC_*` overrides or a fresh terminal only if repeated.

**`E_SCOPE` from a pairmux call.** You (or a role agent) addressed something outside its layer.
Role agents only ever call `pairmux report`; you drive `ideate`, `plan`, `build` from your layer.
