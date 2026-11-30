# llm::build_request <prompt> [system] — write REQUEST file. Inspectable.
llm::build_request() {
  local prompt="$1" sys="${2:-}"
  local body max
  body="$(jq -n --arg m "$MODEL" --arg s "$sys" --arg p "$prompt" \
    '{model:$m,messages:[{role:"system",content:$s},{role:"user",content:$p}],stream:false}')"
  local bytes=${#body}
  max=$(( bytes / TOKEN_RATIO ))
  (( max < TOKEN_MIN )) && max=$TOKEN_MIN
  (( max > TOKEN_MAX )) && max=$TOKEN_MAX
  body="$(jq --argjson t "$max" '. + {options:{num_predict:$t}}' <<< "$body")"
  printf '%s\n' "$body" > "$REQUEST_FILE"
}

llm::send_request() {
  mv --backup=numbered "$ANSWER_FILE" "$SESSION_DIR/history.txt"
  [[ -f "$REQUEST_FILE" ]] || { echo "llm: no REQUEST" >&2; return 1; }
  local raw
  raw="$(curl -sS --max-time "$TIMEOUT" \
    -H 'Content-Type: application/json' \
    -d @"$REQUEST_FILE" \
    "http://$ADDRESS:$PORT/$CHAT_PATH" 2>&1)" || {
    echo "llm: curl failed: $raw" >&2; return 1
  }
  printf '%s\n' "$raw" > "$RAW_FILE"
  local content
  content="$(jq -r '.message.content' <<< $raw)"
  jq -r '.message.content' "$RAW_FILE" > $ANSWER_FILE
  jq -r '.message.thinking' "$RAW_FILE" > $THOUGHT_FILE
  if [[ -z "$content" ]]; then
	  echo "llm: no content in response:" >&2
	  echo "maybe:" >&2
	  ots $THOUGHT_FILE >&2
	  return 1
  fi
}

# llm::ask <prompt> [system] — convenience: build + send in one shot.
llm::ask() {
  llm::build_request "$@"
  llm::send_request
}
