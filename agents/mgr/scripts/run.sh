#!/usr/bin/env bash
# stdin = "name [sub1 sub2 ...] [description...]"
# Creates a manager agent: a router that dispatches to sub-agents by trigger prefix.
set -euo pipefail
INPUT="$(cat)"
NAME="$(awk '{print $1}' <<< $INPUT)"
shift_words=("$@")
# Parse subs: words starting with @
SUBS=() DESC_WORDS=()
for w in "${shift_words[@]}"; do
  [[ "$w" == @* ]] && SUBS+=("${w#@}") || DESC_WORDS+=("$w")
done
DESC="${DESC_WORDS[*]:-$NAME manager}"
DIR="$MGR_ROOT/$NAME"
[[ -d "$DIR" ]] && { echo "mgr: '$NAME' exists" >&2; exit 1; }
mkdir -p "$DIR/scripts"

# Manager config: triggers = manager keywords + sub-agent names
TRIG_LIST=("$NAME" "mgr")
for s in "${SUBS[@]}"; do TRIG_LIST+=("$s"); done
TRIG_FMT="$(printf '"%s" ' "${TRIG_LIST[@]}")"

cat > "$DIR/config" <<CFG
# $NAME — $DESC (manager)
TRIGGERS=($TRIG_FMT)
MGR_SUBS=($(printf '"%s" ' "${SUBS[@]}"))
CFG

# Manager script: on input, find best sub-agent and delegate.
cat > "$DIR/scripts/run.sh" <<'MGR'
#!/usr/bin/env bash
# Manager dispatch: scan input against sub-agents' triggers, delegate to best.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$HERE/../../../config"
source "$HERE/../../../lib/core.sh"
source "$HERE/../../../lib/llm.sh"
source "$HERE/../../../lib/thought.sh"
agent::load "$HERE"
INPUT="$(cat)"

BEST="" BEST_SCORE=0
for sub in "${MGR_SUBS[@]}"; do
  SUBDIR="$(agent::resolve "$sub" 2>/dev/null)" || continue
  ( source "$SUBDIR/config" 2>/dev/null
    local score=0
    for tok in "${TRIGGERS[@]:-}"; do
      [[ "${INPUT,,}" == *"${tok:0:$TOKEN_LEN}"* ]] && (( score++ ))
    done
    (( score > 0 )) && printf '%d %s\n' "$score" "$sub"
  )
done | sort -rn | read -r BEST_SCORE BEST

if [[ -n "$BEST" ]]; then
  SUBDIR="$(agent::resolve "$BEST")"
  agent::load "$SUBDIR"
  agent::ask "$SUBDIR" "$INPUT"
else
  # No sub matched — ask LLM to route
  llm::ask "Route this to one of: ${MGR_SUBS[*]}. Reply only the name.
Input: $INPUT" | tr -d '[:space:]' | {
    read -r ROUTE
    SUBDIR="$(agent::resolve "$ROUTE" 2>/dev/null)" || { echo "$INPUT"; exit 0; }
    agent::load "$SUBDIR"
    agent::ask "$SUBDIR" "$INPUT"
  }
fi
MGR
chmod +x "$DIR/scripts/run.sh"
echo "mgr: created $NAME → $DIR (subs: ${SUBS[*]:-none})"
