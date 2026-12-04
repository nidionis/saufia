#!/usr/bin/env bash
set -euo pipefail

mkdir -p "$QUERY"
QUERY_DIR=$(mktemp -d "$QUERY/request.XXXXXX")
if (($#)); then
  printf '%s\n' "$*" > "$QUERY_DIR/input"
else
  cat > "$QUERY_DIR/input"
fi

BODY=${BODY:-'{model:$model,system:$system,prompt:$prompt,stream:false}'}
jq -n \
  --arg model "$MODEL" \
  --rawfile system "${SYSTEM:-/dev/null}" \
  --rawfile prompt "$QUERY_DIR/input" \
  "$BODY" \
  > "$QUERY_DIR/sent"

curl --fail-with-body --silent --show-error \
  "$HOST/$API" -d @"$QUERY_DIR/sent" > "$QUERY_DIR/raw"
jq -er "${RESULT:-.response}" "$QUERY_DIR/raw"
