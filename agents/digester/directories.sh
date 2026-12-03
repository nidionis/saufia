#!/usr/bin/env bash
set -euo pipefail

root=$1
find "$root" -depth -type d ! -path "*/$DIGEST_DIR" -print0 |
while IFS= read -r -d '' dir; do
  digest=$dir/$DIGEST_DIR
  mkdir -p "$digest"
  {
    for file in "$digest/files"/*.summary; do
      [[ -f $file ]] && cat "$file"
    done
    for child in "$dir"/*/"$DIGEST_DIR"/_dir.summary; do
      [[ -f $child ]] && cat "$child"
    done
  } > "$digest/input"
  if [[ -s $digest/input ]]; then
    "$SAUFIA/bin/saufia" "$SUMMARIZER" < "$digest/input" > "$digest/_dir.summary"
  fi
  rm -f "$digest/input"
done
