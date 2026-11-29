# llm::providers — providers with a built-in OpenAI-compatible endpoint.
llm::providers() {
  printf '%s\n' \
    ollama ollama-cloud openai anthropic openrouter groq mistral \
    deepseek xai together fireworks cerebras gemini any custom
}

# llm::is_provider <name> — is this a provider prefix we understand?
llm::is_provider() {
  local name="${1:-}" p
  [[ -n "$name" ]] || return 1
  while IFS= read -r p; do
    [[ "$name" == "$p" ]] && return 0
  done < <(llm::providers)
  return 1
}

# llm::provider_base <provider> [base] — API base, without /chat/completions.
# A per-agent base wins, then LLM_BASE_URL, then the provider default.
llm::provider_base() {
  local provider="${1:-}" base="${2:-${LLM_BASE_URL:-}}"
  case "$provider" in
    ollama)       printf '%s' "${base:-${OLLAMA_URL:-http://127.0.0.1:11434}}" ;;
    ollama-cloud) printf '%s' "${base:-https://ollama.com/v1}" ;;
    openai)       printf '%s' "${base:-https://api.openai.com/v1}" ;;
    anthropic)    printf '%s' "${base:-https://api.anthropic.com/v1}" ;;
    openrouter)   printf '%s' "${base:-https://openrouter.ai/api/v1}" ;;
    groq)         printf '%s' "${base:-https://api.groq.com/openai/v1}" ;;
    mistral)      printf '%s' "${base:-https://api.mistral.ai/v1}" ;;
    deepseek)     printf '%s' "${base:-https://api.deepseek.com/v1}" ;;
    xai)          printf '%s' "${base:-https://api.x.ai/v1}" ;;
    together)     printf '%s' "${base:-https://api.together.xyz/v1}" ;;
    fireworks)    printf '%s' "${base:-https://api.fireworks.ai/inference/v1}" ;;
    cerebras)     printf '%s' "${base:-https://api.cerebras.ai/v1}" ;;
    gemini)       printf '%s' "${base:-https://generativelanguage.googleapis.com/v1beta/openai}" ;;
    any|custom)   printf '%s' "$base" ;;
    *)            printf '%s' "$base" ;;
  esac
}

# llm::provider_key_var <provider> — environment variable holding its key.
llm::provider_key_var() {
  case "${1:-}" in
    ollama-cloud) printf 'OLLAMA_API_KEY' ;;
    openai)       printf 'OPENAI_API_KEY' ;;
    anthropic)    printf 'ANTHROPIC_API_KEY' ;;
    openrouter)   printf 'OPENROUTER_API_KEY' ;;
    groq)         printf 'GROQ_API_KEY' ;;
    mistral)      printf 'MISTRAL_API_KEY' ;;
    deepseek)     printf 'DEEPSEEK_API_KEY' ;;
    xai)          printf 'XAI_API_KEY' ;;
    together)     printf 'TOGETHER_API_KEY' ;;
    fireworks)    printf 'FIREWORKS_API_KEY' ;;
    cerebras)     printf 'CEREBRAS_API_KEY' ;;
    gemini)       printf 'GEMINI_API_KEY' ;;
    *)            printf 'LLM_API_KEY' ;;
  esac
}

# llm::needs_key <provider> — local and custom endpoints may omit auth.
llm::needs_key() {
  case "${1:-}" in
    ollama|any|custom) return 1 ;;
    *) return 0 ;;
  esac
}
