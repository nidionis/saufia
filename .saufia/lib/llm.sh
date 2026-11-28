# llm::resolve [provider] [model] — apply provider:model prefixes.
# A known prefix wins over AGENT_PROVIDER/LLM_PROVIDER; an unknown prefix stays
# part of the model name, so Ollama tags like qwen3:0.6b still work.
llm::resolve() {
  local provider="${1:-${AGENT_PROVIDER:-${LLM_PROVIDER:-ollama}}}"
  local model="${2:-${AGENT_MODEL:-${LLM_MODEL:-}}}"
  local prefix
  if [[ "$model" == *:* ]]; then
    prefix="${model%%:*}"
    if llm::is_provider "$prefix"; then
      provider="$prefix"
      model="${model#*:}"
    fi
  fi
  LLM_ACTIVE_PROVIDER="$provider"
  LLM_ACTIVE_MODEL="$model"
}

# llm::is_local_model [model] — true for a local Ollama endpoint only.
llm::is_local_model() {
  llm::resolve "${AGENT_PROVIDER:-${LLM_PROVIDER:-ollama}}" "${1:-}"
  [[ "$LLM_ACTIVE_PROVIDER" == "ollama" ]] || return 1
  case "${OLLAMA_URL:-http://127.0.0.1:11434}" in
    http://127.0.0.1*|http://localhost*|http://\[::1\]*) return 0 ;;
    *) return 1 ;;
  esac
}

# llm::chat <prompt> [system] [opts-json] — one entry point for every provider.
# Local Ollama keeps its native API; everything else uses OpenAI-compatible
# chat completions with an optional bearer key.
llm::chat() {
  local prompt="$1" sys="${2:-}" opts="${3:-{\}}"
  local raw rc
  llm::resolve
  if [[ "$LLM_ACTIVE_PROVIDER" == "ollama" ]]; then
    raw="$(ollama::chat "$prompt" "$sys" "$opts")"
  else
    raw="$(llm::openai_chat "$LLM_ACTIVE_PROVIDER" "$LLM_ACTIVE_MODEL" "$prompt" "$sys" "$opts")"
  fi
  rc=$?
  (( rc == 0 )) || return "$rc"
  printf '%s\n' "$raw" | llm::strip_think
}

# llm::strip_think — strip model reasoning/thinking blocks from LLM answers.
# Reads the answer from stdin, writes the cleaned answer to stdout.
llm::strip_think() {
  awk '
    BEGIN { strip = 0 }
    {
      if (strip) {
        if ($0 ~ /^```/ || $0 ~ /<\/thinking>/) { strip = 0 }
        next
      }
      if ($0 ~ /^```thinking/ || $0 ~ /^<thinking/ || $0 ~ /^\[?thinking/) {
        strip = 1
        if ($0 ~ /<\/thinking>/) { strip = 0 }
        next
      }
      print $0
    }
  '
}
