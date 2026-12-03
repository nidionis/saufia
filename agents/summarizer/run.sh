#!/usr/bin/env bash
set -euo pipefail

if (($#)); then input=$*; else input=$(cat); fi
printf 'Summarize faithfully and concisely:\n\n%s\n' "$input" |
  "$SAUFIA/bin/saufia" @default
