#!/usr/bin/env bash
set -euo pipefail

if (($#)); then input=$*; else input=$(cat); fi
printf 'Extract the most useful facts for the request. Keep relevant details and source paths.\n\n%s\n' "$input" |
  "$SAUFIA/bin/saufia" @summarizer
