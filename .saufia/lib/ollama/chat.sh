ollama::chat() {
  local prompt="$1" sys="${2:-}" opts="${3:-{\}}"
  local url="${AGENT_BASE_URL:-${OLLAMA_URL:-http://127.0.0.1:11434}}"
  local key="${AGENT_API_KEY:-${OLLAMA_API_KEY:-}}"
  local timeout="${AGENT_TIMEOUT:-${LLM_TIMEOUT:-${TIMEOUT:-30}}}"
  local payload out status content err

  payload="$(jq -n \
    --arg m "${AGENT_MODEL:-${MODEL:-llama3}}" --arg s "$sys" --arg p "$prompt" --argjson o "$opts" \
    '{model:$m,messages:[{role:"system",content:$s},{role:"user",content:$p}],stream:false,options:$o}')" \
    || return 1
  out="$(mktemp "${TMPDIR:-/tmp}/saufia-ollama.XXXXXX")" || return 1

  # Feed the auth header through stdin so the key never appears in curl's argv.
  if [[ -n "$key" ]]; then
    status="$(printf 'Authorization: Bearer %s\n' "$key" | \
      curl -sS --max-time "$timeout" \
      -H @- -H 'Content-Type: application/json' -d "$payload" \
      -o "$out" -w '%{http_code}' "$url/api/chat" 2>/dev/null)" || {
      echo "ollama: unreachable ($url) — run: ollama serve &" >&2
      rm -f "$out"
      return 1
    }
  else
    status="$(curl -sS --max-time "$timeout" \
      -H 'Content-Type: application/json' -d "$payload" \
      -o "$out" -w '%{http_code}' "$url/api/chat" 2>/dev/null)" || {
      echo "ollama: unreachable ($url) — run: ollama serve &" >&2
      rm -f "$out"
      return 1
    }
  fi

  case "$status" in
    2??) ;;
    401|403)
      echo "ollama: rejected OLLAMA_API_KEY (HTTP $status)" >&2
      rm -f "$out"
      return 1
      ;;
    429)
      echo "ollama: rate limited (HTTP 429)" >&2
      rm -f "$out"
      return 1
      ;;
    *)
      echo "ollama: HTTP $status: $(head -c 400 "$out" | tr '\n' ' ')" >&2
      rm -f "$out"
      return 1
      ;;
  esac

  content="$(jq -r '.message.content // empty' "$out" 2>/dev/null)"
  if [[ -z "$content" ]]; then
    err="$(jq -r '.error // empty' "$out" 2>/dev/null)"
    echo "ollama: ${err:-empty response}" >&2
    rm -f "$out"
    return 1
  fi
  rm -f "$out"
  printf '%s\n' "$content"
}
