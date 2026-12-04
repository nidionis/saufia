#!/usr/bin/env bash
set -euo pipefail

if (($#)); then query=$*; else query=$(cat); fi
dir=$CONTEXT
best_score=-1

for summary in $dir/$DIGEST_DIR/* ; do
  [[ -d $summary ]] && summary+=/$DIGEST_DIR
  score=$(cat "$summary" | "$SAUFIA/bin/saufia" "$COMPARE_AGENT" "$query")
  if [[ $score -gt $best_score ]]; then
    best=$summary
    best_score=$score
  fi
done

echo $best
