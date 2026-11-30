# agent::resolve <name> — exact path or unique leaf.
agent::resolve() {
  # local n="${1#@}" d
  # [[ -d "$AGENTS/$n" ]] && { printf '%s\n' "$AGENTS/$n"; return 0; }
  # local hits=()
  # while IFS= read -r -d '' d; do
  #   [[ "$(basename "$d")" == "$n" ]] && hits+=("$d")
  # done < <(find "$AGENTS" -mindepth 1 -type d -print0 2>/dev/null)
  # case ${#hits[@]} in
  #   1) printf '%s\n' "${hits[0]}" ;;
  #   0) return 1 ;;
  #   *) printf 'ambiguous: %s\n' "${hits[*]}" >&2; return 2 ;;
  # esac
  AGENT_DIR="$(find $AGENTS -type d -name $AGENT_NAME)"
  echo $AGENT_DIR
}

# agent::load <dir> — source config chain root→leaf.
agent::load() {
  # local d="$1" chain=()
  # while [[ "$d" == "$AGENTS"* ]]; do
  #   [[ -f "$d/config" ]] && chain+=("$d/config")
  #   [[ "$d" == "$AGENTS" ]] && break
  #   d="$(dirname "$d")"
  # done
  # local i; for (( i=${#chain[@]}-1; i>=0; i-- )); do source "${chain[i]}"; done
  # AGENT_DIR="$1" AGENT_NAME="${1#"$AGENTS/"}"
  AGENT_NAME="${1:-$DEFAULT}"
  AGENT_DIR=$(agent::resolve $AGENT_NAME)
  source $AGENT_DIR/config
}

# agent::ask <dir> <question> — full pipeline: QUESTION → REQUEST → ANSWER.
# If agent has scripts/run.sh, IT builds the REQUEST. Otherwise, default builder.
agent::ask() {
  local agent="$1"
  local input="$2"
  local run="$dir/run.sh"

  printf '%s\n' "$input" | "$run"

  local sys=""
  [[ -f "$dir/prompt" ]] && sys="$(cat $dir/prompt)"
  llm::build_request "$input" "$sys"
  llm::send_request > "$ANSWER_FILE"
  #cat "$ANSWER_FILE"
}

# agent::trigger <input> — best match by prefix overlap.
agent::trigger() {
  local input="${1,,}" dir
  while IFS= read -r -d '' dir; do
    [[ -f "$dir/config" ]] || continue
    ( source "$dir/config" 2>/dev/null
      local score=0 tok
      for tok in "${TRIGGERS[@]:-}"; do
        [[ "$input" == *"${tok:0:$TOKEN_LEN}"* ]] && (( score++ ))
      done
      (( score > 0 )) && printf '%d %s\n' "$score" "${dir#"$AGENTS/"}"
    )
  done < <(find "$AGENTS" -mindepth 1 -maxdepth 2 -type d -print0 2>/dev/null) |
  sort -rn | head -1 | awk '{print $2}'
}
