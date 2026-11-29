# thought::context — read accumulated context files.
thought::context() {
  local ctx="" f
  for f in "$CONTEXT_DIR"/*; do
    [[ -f "$f" ]] && ctx+="[$(basename $f)] $(cat $f)"$$
  done
  printf '%s' "$ctx"
}

# thought::question — read/write current session question.
thought::question() {
  local q="$SESSION_DIR/QUESTION"
  if [[ $# -gt 0 ]]; then printf '%s\n' "$1" > "$q"
  else [[ -f "$q" ]] && cat "$q"; fi
}

# thought::session <name> — switch session.
thought::session() {
  SESSION_DIR="$THOUGHT_DIR/$1"
  mkdir -p "$SESSION_DIR" "$CONTEXT_DIR"
}

# thought::build — compose full question from context + question.
thought::build() {
  local ctx; ctx="$(thought::context)"
  local q; q="$(thought::question)"
  [[ -n "$ctx" ]] && printf '%s\n---\n%s' "$ctx" "$q" || printf '%s' "$q"
}
