#!/bin/sh
# watch-stage.sh <terminal> [budget-seconds] [slice-seconds]
# Blocks until the role agent in <terminal> reports, needs an answer, or the budget runs out.
#
# Why not a single `pairmux wait --note`: agent TUIs keep redrawing, so a permission or trust
# dialog never makes the terminal idle, and redraws split the dialog text in the journal so
# `--pattern` cannot see it. Only the rendered screen shows it. So: wait for a report in slices,
# and look at the screen between slices.
#
# Exit codes (stdout says the same in its first word):
#   0 REPORT  <note text>         — the agent ran `pairmux report`. The note stays pending until
#                                   your next `pairmux send` to this terminal, so always send the
#                                   next instruction before watching again (else it replays).
#   3 PROMPT  + screen tail       — a dialog needs an answer (permission, trust, login, choice)
#   4 TIMEOUT + screen tail       — budget spent; inspect, then call again or ask the human
#   5 DEAD                        — the agent exited
# Keep the budget under your shell tool's own timeout (e.g. 540) and call again on TIMEOUT.
set -u
t=${1:?usage: watch-stage.sh <terminal> [budget-seconds] [slice-seconds]}
budget=${2:-540}; slice=${3:-45}
prompt_re='Do you want to (proceed|make this edit|create|allow)|Run this command\?|requires approval|Requesting permission|trust (this|the contents of this) (folder|project)|Sign in|Log in to|Press Enter to continue|\(y/n\)|\[y/N\]|\[Y/n\]'
start=$(date +%s)
while :; do
  out=$(pairmux wait "$t" --note --timeout "${slice}s" 2>&1); rc=$?
  first=$(printf '%s\n' "$out" | head -n1)
  case "$first" in
    note*) printf 'REPORT  %s\n' "$(printf '%s\n' "$out" | sed -n '2,/^next:/p' | sed '$d')"
           exit 0 ;;
    dead*|*E_DEAD*) echo "DEAD    $t exited"; exit 5 ;;
  esac
  [ "$rc" -ne 0 ] && case "$first" in timeout*) ;; *) printf 'ERROR   %s\n' "$out"; exit 6;; esac
  screen=$(pairmux peek "$t" --screen 2>&1 | grep -v '^[[:space:]]*$' | grep -v '^[╌─━ ]*$' | sed '/^next:/,$d')
  if printf '%s\n' "$screen" | tail -n 25 | grep -Eq "$prompt_re"; then
    echo "PROMPT  $t is waiting for an answer — decide within the brief, else hand to the human"
    printf '%s\n' "$screen" | tail -n 20; exit 3
  fi
  if [ $(( $(date +%s) - start + slice )) -gt "$budget" ]; then
    echo "TIMEOUT $t has not reported yet; last screen:"; printf '%s\n' "$screen" | tail -n 12; exit 4
  fi
done
