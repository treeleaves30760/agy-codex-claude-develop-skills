#!/bin/sh
# Checks that every tool of the pipeline is installed. Never logs in, installs or
# prints secret values; it only reports what the human must fix.
set -u
fail=0
ok()   { printf 'ok    %s\n' "$*"; }
bad()  { printf 'FAIL  %s\n' "$*"; fail=1; }
warn() { printf 'warn  %s\n' "$*"; }
ver_ge() { # ver_ge A B → A >= B (dotted numeric)
  [ "$(printf '%s\n%s\n' "$2" "$1" | sort -t. -k1,1n -k2,2n -k3,3n | head -n1)" = "$2" ]
}
for t in pairmux agy alc claude git; do
  if command -v "$t" >/dev/null 2>&1; then ok "$t: $(command -v "$t")"; else bad "$t not found on PATH"; fi
done
if command -v pairmux >/dev/null 2>&1; then
  pv=$(pairmux version 2>/dev/null | grep -Eo '[0-9]+\.[0-9]+\.[0-9]+' | head -n1)
  if [ -n "$pv" ] && ver_ge "$pv" 1.6.0; then ok "pairmux $pv (>= 1.6.0: panes use the caller's environment)"
  else bad "pairmux ${pv:-?} < 1.6.0 — upgrade: uv tool install --upgrade pairmux (ask the user first)"; fi
fi
command -v claude >/dev/null 2>&1 && ok "claude $(claude --version 2>/dev/null | head -n1)"
command -v agy >/dev/null 2>&1 && ok "agy $(agy --version 2>/dev/null | head -n1)"
am=${ACC_AGY_MODEL:-gemini-4-neon-high}
case "$am" in gemini-4-neon-*|gemini-4-carbon-*) ;; *) bad "ACC_AGY_MODEL=$am is not Gemini 4 Neon/Carbon";; esac
if command -v agy >/dev/null 2>&1; then
  if agy models 2>/dev/null | grep -q "^${am}[[:space:]]"; then ok "ideator model $am offered by agy"
  else bad "ideator model $am not in 'agy models' (choose gemini-4-neon-* or gemini-4-carbon-*)"; fi
fi
pm=${ACC_PLANNER_MODEL:-gpt-6.2-astra}
if command -v alc >/dev/null 2>&1; then
  if out=$(alc models 2>/dev/null); then
    if printf '%s\n' "$out" | grep -q -- "- $pm:"; then ok "planner model $pm offered by the alc Codex bridge (effort ${ACC_PLANNER_EFFORT:-max})"
    else bad "planner model $pm not in 'alc models'"; fi
  else warn "alc models failed — the human may need to log in to Codex (codex login / alc doctor)"; fi
fi
ok "implementer model ${ACC_IMPL_MODEL:-claude-opus-5-5} effort ${ACC_IMPL_EFFORT:-medium} (checked on screen after launch)"
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then ok "inside a git work tree"
else warn "not inside a git work tree — review stage relies on git diff"; fi
for v in ANTHROPIC_BASE_URL ANTHROPIC_MODEL; do
  printenv "$v" >/dev/null 2>&1 && warn "$v is set here; launchers unset it for children (value not shown)"
done
if [ "$fail" -eq 0 ]; then echo "preflight: ready"; else echo "preflight: fix the FAIL lines first"; fi
exit "$fail"
