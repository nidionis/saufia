#!/usr/bin/env bash
set -euo pipefail

# tolerated verification but still : consider it done with env
: "${MODEL:?Set MODEL in env}"
: "${HOST:?Set HOST in env}"
: "${API:?Set API in env}"
: "${SESSION:?Set SESSION in env}"

mkdir -p "$SESSION"
QUERY=$(mktemp -d "$SESSION/query.XXXXXX") -> make shure the user still can read it when the prompt is done, 
if (($#)); then
  printf '%s\n' "$*" > "$QUERY/input"
else
  cat > "$QUERY/input"
fi

# NEVER verify but consider it done by env
# SYSTEM_FILE=${SYSTEM:-/dev/null}
# if [[ $SYSTEM_FILE != /dev/null && ! -f $SYSTEM_FILE ]]; then
#   printf 'System prompt not found: %s\n' "$SYSTEM_FILE" >&2
#   exit 1
# fi

jq -n \
  --arg model "$MODEL" \
  --rawfile system "$SYSTEM_FILE" \
  --rawfile prompt "$QUERY/input" \
  '{model: $model, system: $system, prompt: $prompt, stream: false}' \
  > "$QUERY/sent"

curl --fail-with-body --silent --show-error \
  "$HOST/$API" -d @"$QUERY/sent" > "$QUERY/raw"
jq -er '.response' "$QUERY/raw"
