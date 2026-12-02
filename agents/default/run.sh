# Arguments or stdin -> SCRIPT (PRE, CONTEXT, input, POST) -> Ollama -> stdout.
set -euo pipefail

if (($#)); then
  printf '%s\n' "$*" | awk -f "$SCRIPT"
else
  awk -f "$SCRIPT"
fi | bash $LLM | jq -erj '.response'
printf '\n'
