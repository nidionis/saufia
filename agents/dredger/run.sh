#!/usr/bin/env bash
set -euo pipefail

if (($#)); then query=$*; else query=$(cat); fi
best=
best_score=-1
while IFS= read -r file; do
  score=$("$SAUFIA/bin/saufia" @tools/compare "$query" < "$file")
  if awk -v score="$score" -v best="$best_score" 'BEGIN { exit !(score > best) }'; then
    best=$file
    best_score=$score
  fi
done < <(find "$SEARCH_ROOT" -type f)

{
  if [[ -n $best ]]; then
    printf 'Best context: %s\n\n' "$best"
    cat "$best"
  else
    printf 'No local context found for: %s\n' "$query"
  fi
} # | "$SAUFIA/bin/saufia" @digester
# using digester here is a proof of your missunderstanding :
# This agent should find a contexts from digested context
# ("routed" by dotfiles .digest)
