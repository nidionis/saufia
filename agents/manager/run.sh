#!/usr/bin/env bash
set -euo pipefail

choose_trigger() {
  local text=$1 candidate priority best_priority=-1 best=
  local -a candidates=()
  mapfile -t candidates < <(grep -oE '@[A-Za-z0-9_-]+(/[A-Za-z0-9_-]+)*' <<<"$text")
  for candidate in "${candidates[@]}"; do
    if ! priority=$("$SAUFIA/bin/saufia" --priority "$candidate"); then
      printf 'manager: unable to read priority for %s\n' "$candidate" >&2
      return 2
    fi
    [[ $priority =~ ^[0-9]{1,6}$ ]] || {
      printf 'manager: invalid priority for %s: %s\n' "$candidate" "$priority" >&2
      return 2
    }
    if ((10#$priority > best_priority)); then
      best_priority=$((10#$priority))
      best=$candidate
    fi
  done
  printf '%s' "$best"
}

resolve_payload() {
  local text=$1 ancestry=$2 trigger target before after formatted child_output stack_markers status
  local SAUFIA_STACK=$ancestry
  export SAUFIA_STACK
  while true; do
    if trigger=$(choose_trigger "$text"); then
      :
    else
      return $?
    fi
    [[ -n $trigger ]] || break
    target=${trigger#@}
    case "$ancestry" in
      *"|$target|"*)
        printf 'manager: recursive trigger cycle: %s -> %s\n' "${ancestry#|}" "$target" >&2
        return 3
        ;;
    esac
    stack_markers=${ancestry//[^|]/}
    if ((${#stack_markers} - 1 >= MAX_AGENT_DEPTH)); then
      printf 'manager: maximum trigger depth (%s) exceeded\n' "$MAX_AGENT_DEPTH" >&2
      return 3
    fi

    before=${text%%"$trigger"*}
    after=${text#*"$trigger"}
    formatted=$(printf 'Triggered agent: %s\n\nFull request:\n%s\n\nText before trigger:\n%s\n\nText after trigger:\n%s\n\nReturn only the result for this trigger. Do not repeat the request or emit agent trigger tokens.\n' \
      "$trigger" "$text" "$before" "$after")
    if child_output=$(printf '%s\n' "$formatted" |
      SAUFIA_STACK="$ancestry" "$SAUFIA/bin/saufia" "$trigger"); then
      :
    else
      status=$?
      return "$status"
    fi
    if child_output=$(resolve_payload "$child_output" "${ancestry}${target}|"); then
      :
    else
      status=$?
      return "$status"
    fi
    text=${text/"$trigger"/"$child_output"}
  done
  printf '%s' "$text"
}

if (($#)); then
  request=$*
else
  request=$(cat)
fi

[[ ${MAX_AGENT_DEPTH:-} =~ ^[1-9][0-9]{0,2}$ ]] || {
  printf 'manager: MAX_AGENT_DEPTH must be between 1 and 999\n' >&2
  exit 2
}

if resolved=$(resolve_payload "$request" "${SAUFIA_STACK:-|}"); then
  :
else
  status=$?
  exit "$status"
fi
printf '%s\n' "$resolved" |
  "$SAUFIA/bin/saufia" "@${FINAL_AGENT:-default}"
