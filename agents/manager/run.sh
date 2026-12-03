#!/usr/bin/env bash
set -euo pipefail

if (($#)); then text=$*; else text=$(cat); fi
for trigger in $(grep -oE '@[A-Za-z0-9_/-]+' <<< "$text" | sort -u); do
  [[ $trigger == @manager ]] && continue
  result=$(printf '%s\n' "$text" | "$SAUFIA/bin/saufia" "$trigger")
  text=${text/"$trigger"/"$result"}
done
printf '%s\n' "$text" | "$SAUFIA/bin/saufia" "@$FINAL_AGENT"
