#!/usr/bin/env bash
set -euo pipefail
echo coucou
left=$1
if (($# > 1)); then right=$2; else right=$(cat); fi
a=$(printf '%s\n' "$left" | bash "$LLM")
b=$(printf '%s\n' "$right" | bash "$LLM")
paste <(jq -r '.[]' <<< "$a") <(jq -r '.[]' <<< "$b") |
  awk '{ dot += $1 * $2; a += $1 * $1; b += $2 * $2 }
       END { printf "%.4f\n", a && b ? dot / sqrt(a * b) : 0 }'
