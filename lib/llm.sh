# llm::ask <prompt> [system] — single LLM call, token budget from request size.
llm::ask() {
  local prompt="$1" sys="${2:-}"
  local body max
  body="$(jq -n --arg m "$MODEL" --arg s "$sys" --arg p "$prompt" \
    '{model:$m,messages:[{role:"system",content:$s},{role:"user",content:$p}],stream:false}')"
  # TOKEN_MAX proportional to request size
  local bytes=${#body}
  max=$(( bytes / TOKEN_RATIO ))
  (( max < TOKEN_MIN )) && max=$TOKEN_MIN
  (( max > TOKEN_MAX )) && max=$TOKEN_MAX
  body="$(jq --argjson t "$max" '. + {options:{num_predict:$t}}' <<< "$body")"
  echo $body
  curl -sS --max-time "$TIMEOUT" \
    -H 'Content-Type: application/json' \
    -d "$body" \
    "http://$ADDRESS:$PORT$CHAT_PATH" | jq -r '.message.content // .error // empty'
}
