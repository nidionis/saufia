#!/usr/bin/env bash
set -euo pipefail

if (($#)); then
  query=$*
else
  query=$(cat)
fi

[[ $MAX_TERMS =~ ^[1-9][0-9]{0,2}$ && $MAX_MATCHES =~ ^[1-9][0-9]{0,3}$ ]] || {
  printf 'dredger: MAX_TERMS and MAX_MATCHES must be positive integers\n' >&2
  exit 2
}

results=
count=0
terms=$(printf '%s' "$query" | tr -cs '[:alnum:]' '\n')
while IFS= read -r term; do
  [[ ${#term} -ge 3 ]] || continue
  count=$((count + 1))
  ((count <= MAX_TERMS)) || break
  if [[ -d $SEARCH_ROOT ]]; then
    if matches=$(rg -n -i -F --max-count 4 -- "$term" "$SEARCH_ROOT" |
      sed -n "1,${MAX_MATCHES}p"); then
      results+="$matches"$'\n'
    else
      status=$?
      if ((status != 1)); then
        printf 'dredger: search failed for %s in %s\n' "$term" "$SEARCH_ROOT" >&2
        exit "$status"
      fi
    fi
  fi
done <<<"$terms"

if [[ -z $results ]]; then
  results='No matching local context was found.'
fi

printf 'Task or query:\n%s\n\nCandidate local context:\n%s\n\nSelect the best context for an agent. Preserve source paths and useful evidence; do not answer the task itself.\n' \
  "$query" "$results" |
  "$SAUFIA/bin/saufia" @digester
