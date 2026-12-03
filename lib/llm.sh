#!/usr/bin/env bash
source ./env
set -euo pipefail
echo $HOST/$API
#QUERY=$SESSION/query
# $(mktemp -d "$SESSION/query.XXXXXX")
if (($#)); then
  printf '%s\n' "$*" > "$QUERY/input"
else
  cat > "$QUERY/input"
fi

jq -n \
  --arg model "$MODEL" \
  --rawfile system "${SYSTEM:-/dev/null}" \
  --rawfile prompt "$QUERY/input" \
  '{model: $model, system: $system, prompt: $prompt, stream: false}' \
  > "$QUERY/sent"

curl --fail-with-body --silent --show-error \
  "$HOST/$API" -d @"$QUERY/sent" > "$QUERY/raw"
jq -er '.response' "$QUERY/raw"
