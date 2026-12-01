# ARGS ou stdin → SCRIPT (PRE, CONTEXT, stdin, POST) → Ollama → stdout.
(( $# )) && exec <<<"$*"
awk -f "$SCRIPT" |
  jq -Rs --arg model "$MODEL" --rawfile system "$SYSTEM" --argjson stream "$STREAM" \
    '{$model, $system, prompt: ., $stream}' |
  curl -sN "$HOST/$API" -d @- | jq -j .response
echo
