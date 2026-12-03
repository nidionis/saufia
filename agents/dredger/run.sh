#!/usr/bin/env bash
set -euo pipefail

if (($#)); then query=$*; else query=$(cat); fi
dir=$SEARCH_ROOT

while [[ -d $dir ]]; do
  best=
  best_score=-1
  for summary in "$dir/$DIGEST_DIR/files"/*.summary "$dir"/*/"$DIGEST_DIR"/_dir.summary; do
    [[ -f $summary ]] || continue
    score=$(cat "$summary" | "$SAUFIA/bin/saufia" "$COMPARE_AGENT" "$query")
    if awk -v score="$score" -v best="$best_score" 'BEGIN { exit !(score > best) }'; then
      best=$summary
      best_score=$score
    fi
  done
  [[ -n $best ]] || break
  if [[ $best == */"$DIGEST_DIR"/_dir.summary ]]; then
    dir=${best%/"$DIGEST_DIR"/_dir.summary}
  else
    file=${best%/$DIGEST_DIR/files/*}
    file=$file/${best##*/}; file=${file%.summary}
    if [[ -f $file ]]; then
      printf 'Best context: %s\n\n' "$file"
      cat "$file"
    else
      cat "$best"
    fi
    exit
  fi
done

printf 'No digested context found under %s\n' "$SEARCH_ROOT" >&2
exit 1
