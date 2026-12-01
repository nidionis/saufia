#!/usr/bin/env bash
# ARGS ou stdin → script.awk → lib/llm (prompt système : prompts/system)
set -euo pipefail
(( $# )) && exec <<<"$*"
SYSTEM=$(<prompts/system)
export SYSTEM
awk -v TOKEN="$TOKEN" -v FORMAT="$FORMAT" -v SAUFIA="$SAUFIA" -f script.awk |
  "$SAUFIA/lib/llm"
