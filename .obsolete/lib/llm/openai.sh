# llm::openai_body <model> <system> <prompt> <opts-json> [max-field]
# Translate Ollama-style options to the OpenAI chat-completions shape.
llm::openai_body() {
  local model="$1" sys="$2" prompt="$3" opts="$4"
  local maxfield="${5:-${LLM_MAX_TOKENS_FIELD:-max_tokens}}"
  jq -n --arg m "$model" --arg s "$sys" --arg p "$prompt" --argjson o "$opts" \
    --arg maxfield "$maxfield" '
      def pick($k): if ($o[$k] != null) then {($k): $o[$k]} else {} end;
      {
        model: $m,
        messages: ((if $s != "" then [{role:"system",content:$s}] else [] end)
                   + [{role:"user",content:$p}]),
        stream: false
      }
      + pick("temperature") + pick("top_p") + pick("seed")
      + (if $o["num_predict"] != null then {($maxfield): $o["num_predict"]} else {} end)
    '
}

# llm::openai_url <provider> [base] [chat-url] — full chat-completions URL.
# A per-agent chat URL is an escape hatch for Azure-style deployment URLs.
llm::openai_url() {
  local provider="${1:-}" base="${2:-}" chat_url="${3:-${LLM_CHAT_URL:-}}"
  if [[ -n "$chat_url" ]]; then
    printf '%s' "$chat_url"
    return 0
  fi
  base="$(llm::provider_base "$provider" "$base")"
  base="${base%/}"
  printf '%s/chat/completions' "$base"
}

# llm::openai_chat <provider> <model> <prompt> [system] [opts-json]
llm::openai_chat() {
  local provider="$1" model="$2" prompt="$3" sys="${4:-}" opts="${5:-{\}}"
  local key="" header="" keyvar="" url body out status content err
  local base="${AGENT_BASE_URL:-${LLM_BASE_URL:-}}"
  local chat_url="${AGENT_CHAT_URL:-${LLM_CHAT_URL:-}}"
  local timeout="${AGENT_TIMEOUT:-${LLM_TIMEOUT:-${TIMEOUT:-30}}}"
  local maxfield="${AGENT_MAX_TOKENS_FIELD:-${LLM_MAX_TOKENS_FIELD:-max_tokens}}"
  local auth_header="${AGENT_AUTH_HEADER:-${LLM_AUTH_HEADER:-Authorization}}"
  local auth_scheme="${AGENT_AUTH_SCHEME-${LLM_AUTH_SCHEME-Bearer}}"

  if [[ -z "$model" ]]; then
    echo "llm: no model for provider '$provider' — set LLM_MODEL or AGENT_MODEL" >&2
    return 1
  fi

  url="$(llm::openai_url "$provider" "$base" "$chat_url")"
  if [[ -z "$url" || "$url" == "/chat/completions" ]]; then
    echo "llm: provider '$provider' needs LLM_BASE_URL (or LLM_CHAT_URL)" >&2
    return 1
  fi

  if key="$(llm::provider_key "$provider" "${AGENT_API_KEY:-}")"; then
    header="$(llm::auth_header "$key" "$auth_header" "$auth_scheme")"
  elif llm::needs_key "$provider"; then
    keyvar="$(llm::provider_key_var "$provider")"
    echo "llm: provider '$provider' needs an API key — set ${keyvar:-LLM_API_KEY} or add it to .saufia/.env" >&2
    return 1
  fi

  body="$(llm::openai_body "$model" "$sys" "$prompt" "$opts" "$maxfield")" || return 1
  out="$(mktemp "${TMPDIR:-/tmp}/saufia-llm.XXXXXX")" || return 1

  # Feed the auth header through stdin so the key never appears in curl's argv.
  if [[ -n "$header" ]]; then
    status="$(printf '%s\n' "$header" | curl -sS --max-time "$timeout" \
      -H @- -H 'Content-Type: application/json' \
      -d "$body" -o "$out" -w '%{http_code}' "$url" 2>/dev/null)" || {
      echo "llm: $provider unreachable ($url)" >&2
      rm -f "$out"
      return 1
    }
  else
    status="$(curl -sS --max-time "$timeout" \
      -H 'Content-Type: application/json' \
      -d "$body" -o "$out" -w '%{http_code}' "$url" 2>/dev/null)" || {
      echo "llm: $provider unreachable ($url)" >&2
      rm -f "$out"
      return 1
    }
  fi

  case "$status" in
    2??) ;;
    401|403)
      echo "llm: $provider authentication failed (HTTP $status) — check \$${keyvar:-LLM_API_KEY}" >&2
      rm -f "$out"
      return 1
      ;;
    429)
      echo "llm: $provider rate limited (HTTP 429)" >&2
      rm -f "$out"
      return 1
      ;;
    *)
      echo "llm: $provider HTTP $status: $(head -c 400 "$out" | tr '\n' ' ')" >&2
      rm -f "$out"
      return 1
      ;;
  esac

  content="$(jq -r '
    (.choices[0].message.content // .choices[0].text)
    | if type == "array" then map(.text // .content // "") | join("") else . // empty end
  ' "$out" 2>/dev/null)"
  if [[ -z "$content" ]]; then
    err="$(jq -r '.error.message // .error // empty' "$out" 2>/dev/null)"
    echo "llm: $provider: ${err:-empty response}" >&2
    rm -f "$out"
    return 1
  fi
  rm -f "$out"
  printf '%s\n' "$content"
}
