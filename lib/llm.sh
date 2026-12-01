jq -Rs --arg model "$MODEL" --rawfile system "$SYSTEM" --argjson stream "$STREAM" \
    '{$model, $system, prompt: ., $stream}' |
  curl -sN "$HOST/$API" -d @- > $LAST_QUERY
echo
