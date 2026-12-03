#!/usr/bin/env bash
set -euo pipefail

left=$1
if (($# > 1)); then right=$2; else right=$(cat); fi
#embed() {
#  jq -n --arg model "$EMBED_MODEL" --arg prompt "$1" \
#    '{model: $model, prompt: $prompt}' |
#    curl --fail-with-body --silent --show-error "$HOST/$EMBED_API" -d @-
#}

a=$(($LLM "$left"))
b=$(($LLM "$right"))
paste <(jq -r '.embedding[]' <<< "$a") <(jq -r '.embedding[]' <<< "$b") |
  awk '{ dot += $1 * $2; a += $1 * $1; b += $2 * $2 }
       END { printf "%.4f\n", a && b ? dot / sqrt(a * b) : 0 }'
