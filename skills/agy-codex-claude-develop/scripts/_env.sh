# shellcheck shell=sh
# Sourced by the launchers. Removes variables that would silently redirect a child
# agent to another model, endpoint or parent session (alc, proxies, a parent Claude
# Code). Only names are touched; values are never printed.
for v in ANTHROPIC_BASE_URL ANTHROPIC_MODEL ANTHROPIC_AUTH_TOKEN \
         ANTHROPIC_DEFAULT_OPUS_MODEL ANTHROPIC_DEFAULT_SONNET_MODEL \
         ANTHROPIC_DEFAULT_HAIKU_MODEL ANTHROPIC_SMALL_FAST_MODEL ANTHROPIC_CUSTOM_HEADERS \
         CLAUDE_CODE_USE_BEDROCK CLAUDE_CODE_USE_VERTEX CLAUDE_CODE_USE_FOUNDRY \
         CLAUDECODE CLAUDE_CODE_ENTRYPOINT CLAUDE_CODE_SESSION_ID CLAUDE_CODE_CHILD_SESSION \
         CLAUDE_CODE_SESSION_ATTENDED CLAUDE_CODE_BRIDGE_SESSION_ID CLAUDE_CODE_EXECPATH \
         CLAUDE_CODE_MESSAGING_SOCKET CLAUDE_CODE_MESSAGING_TOKEN CLAUDE_CODE_CHILD_NOTES_DIR \
         CLAUDE_PID CLAUDE_EFFORT; do
  unset "$v" 2>/dev/null || true
done
# Keep explicitly requested API keys (ANTHROPIC_API_KEY, OPENAI_API_KEY): they belong to the user.
