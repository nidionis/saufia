#!/usr/bin/env bash
set -euo pipefail

if (($#)); then
  input=$*
else
  input=$(cat)
fi

printf 'Extract the most relevant facts from this material for the stated task. Keep useful details and discard repetition.\n\n%s\n' "$input" |
  "$SAUFIA/bin/saufia" @summarizer
