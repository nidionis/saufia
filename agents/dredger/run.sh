#!/usr/bin/env bash
set -euo pipefail

if (($#)); then query=$*; else query=$(cat); fi

dir=$SEARCH_ROOT
[[ -d $dir ]] || { printf 'Search root does not exist: %s\n' "$dir" >&2; exit 1; }
shopt -s dotglob nullglob

while :; do
  best=
  best_score=-2

  for child in "$dir"/*; do
    [[ ${child##*/} == "$DIGEST_DIR" ]] && continue

    if [[ -d $child ]]; then
      summary=$child/$DIGEST_DIR/$ROUTING_FILE
      [[ -f $summary ]] || continue
    elif [[ -f $child ]]; then
      summary=$dir/$DIGEST_DIR/${child##*/}
      [[ -f $summary ]] || continue
    else
      continue
    fi

    score=$("$SAUFIA/bin/saufia" "$COMPARE_AGENT" "$query" < "$summary")
    [[ $score =~ ^-?[0-9]+([.][0-9]+)?$ ]] || {
      printf 'Invalid similarity score for %s: %s\n' "$summary" "$score" >&2
      exit 1
    }
    if awk -v score="$score" -v best="$best_score" 'BEGIN { exit !(score > best) }'; then
      best=$child
      best_score=$score
    fi
  done

  [[ -n $best ]] || {
    printf 'No digested context found under %s\n' "$dir" >&2
    exit 1
  }

  if [[ -d $best ]]; then
    dir=$best
    continue
  fi

  printf 'Best context: %s\n\n' "$best"
  cat "$best"
  exit
done
