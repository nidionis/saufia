# Arguments or stdin -> SCRIPT (PRE, CONTEXT, input, POST) -> Ollama -> stdout.
set -euo pipefail

if (($#)); then
  printf '%s\n' "$*" | awk -f "$SCRIPT"
else
  awk -f "$SCRIPT"
fi |
  jq -Rs --arg model "$MODEL" --rawfile system "$SYSTEM" --argjson stream "$STREAM" \
    '{$model, $system, prompt: ., $stream}' |
  curl --fail-with-body --silent --show-error --no-buffer "$HOST/$API" -d @- |
  jq -erj '.response'
printf '\n'
