# thought::context — accumulated context files as string.
thought::context() {
  local ctx="" f
  for f in "$CONTEXT_DIR"/*; do
    [[ -f "$f" ]] && ctx+="[$(basename "$f")] $(cat "$f")"$'\n'
  done
  printf '%s' "$ctx"
}

# thought::question [text] — read/write QUESTION.
thought::question() {
  if [[ $# -gt 0 ]]; then printf '%s\n' "$1" > "$QUESTION_FILE"
  else [[ -f "$QUESTION_FILE" ]] && cat "$QUESTION_FILE"; fi
}

# thought::request [json] — read/write REQUEST (for agent scripts).
thought::request() {
  if [[ $# -gt 0 ]]; then printf '%s\n' "$1" > "$REQUEST_FILE"
  else [[ -f "$REQUEST_FILE" ]] && cat "$REQUEST_FILE"; fi
}

# thought::answer [text] — read/write ANSWER.
thought::answer() {
  if [[ $# -gt 0 ]]; then printf '%s\n' "$1" > "$ANSWER_FILE"
  else [[ -f "$ANSWER_FILE" ]] && cat "$ANSWER_FILE"; fi
}

# thought::build — compose context + question.
thought::build() {
  local ctx; ctx="$(thought::context)"
  local q; q="$(thought::question)"
  [[ -n "$ctx" ]] && printf '%s\n---\n%s' "$ctx" "$q" || printf '%s' "$q"
}
