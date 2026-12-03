#!/usr/bin/env bash
set -euo pipefail

root=$1
find "$root" -type f ! -path "*/$DIGEST_DIR/*" -print0 |
while IFS= read -r -d '' file; do
  dir=${file%/*}
  name=${file##*/}
  mkdir -p "$dir/$DIGEST_DIR/files"
  { printf 'Source: %s\n\n' "$file"; cat "$file"; } |
    "$SAUFIA/bin/saufia" "$SUMMARIZER" > "$dir/$DIGEST_DIR/files/$name.summary"
done
