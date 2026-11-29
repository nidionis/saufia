# llm::load_env_file [file] — read KEY=VALUE pairs without executing shell.
# Existing environment variables win; matching quotes around values are stripped.
llm::load_env_file() {
  local file="${1:-${CONTEXT:-.}/.env}" line key val
  [[ -f "$file" ]] || return 0
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%$'\r'}"
    [[ "$line" =~ ^[[:space:]]*$ ]] && continue
    [[ "$line" =~ ^[[:space:]]*# ]] && continue
    [[ "$line" =~ ^[[:space:]]*(export[[:space:]]+)?([A-Za-z_][A-Za-z0-9_]*)[[:space:]]*=(.*)$ ]] || continue
    key="${BASH_REMATCH[2]}"
    val="${BASH_REMATCH[3]}"
    val="${val#"${val%%[![:space:]]*}"}"
    val="${val%"${val##*[![:space:]]}"}"
    if [[ "$val" =~ ^\"(.*)\"$ ]] || [[ "$val" =~ ^\'(.*)\'$ ]]; then
      val="${BASH_REMATCH[1]}"
    fi
    [[ -n "${!key:-}" ]] && continue
    printf -v "$key" '%s' "$val"
    export "$key"
  done < "$file"
}

# llm::provider_key <provider> [key] — resolve a key: a per-agent key wins,
# then LLM_API_KEY, then the provider's own variable.
llm::provider_key() {
  local provider="${1:-}" override="${2:-}" var val
  if [[ -n "$override" ]]; then
    printf '%s' "$override"
    return 0
  fi
  if [[ -n "${LLM_API_KEY:-}" ]]; then
    printf '%s' "$LLM_API_KEY"
    return 0
  fi
  var="$(llm::provider_key_var "$provider")"
  if [[ -n "$var" ]]; then
    val="${!var:-}"
    if [[ -n "$val" ]]; then
      printf '%s' "$val"
      return 0
    fi
  fi
  if [[ "$provider" == "gemini" ]]; then
    val="${GOOGLE_API_KEY:-}"
    if [[ -n "$val" ]]; then
      printf '%s' "$val"
      return 0
    fi
  fi
  return 1
}

# llm::auth_header <key> [header] [scheme] — build the auth header.
# Omitted header/scheme fall back to LLM_AUTH_HEADER/LLM_AUTH_SCHEME.
llm::auth_header() {
  local key="${1:-}" header="${2:-}" scheme="${3-__unset__}"
  [[ -n "$header" ]] || header="${LLM_AUTH_HEADER:-Authorization}"
  [[ "$scheme" == "__unset__" ]] && scheme="${LLM_AUTH_SCHEME-Bearer}"
  if [[ -n "$scheme" ]]; then
    printf '%s: %s %s' "$header" "$scheme" "$key"
  else
    printf '%s: %s' "$header" "$key"
  fi
}
