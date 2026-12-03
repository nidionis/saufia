#!/usr/bin/env bash
set -euo pipefail
shopt -s extglob

if (($#)); then text=$*; else text=$(cat); fi
pattern="@([[:alnum:]_/-]+)[[:space:]]+([^${STOP_CHARS}]+)"

while [[ $text =~ $pattern ]]; do
  match=${BASH_REMATCH[0]}
  agent=${BASH_REMATCH[1]}
  [[ $agent == manager ]] && break
  request=${BASH_REMATCH[2]}
  request=${request##+([[:space:]])}
  request=${request%%+([[:space:]])}
  result=$(printf '%s\n' "$request" | "$SAUFIA/bin/saufia" "@$agent")
  text=${text/"$match"/"$result"}
done

printf '%s\n' "$text" | "$SAUFIA/bin/saufia" "@$FINAL_AGENT"
