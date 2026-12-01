#!/usr/bin/env bash
# Réinitialise agents/ (garde le noyau : env, factory) et construit les agents.
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"
S=./bin/saufia
find agents -mindepth 1 -maxdepth 1 ! -name env ! -name factory -exec rm -rf {} +

# default : LLM, reçoit le texte qui précède le premier token.
$S @factory default prompts/pre='Shortest answer is good answer.'

# calc : bc sur ARGS ou stdin, appelé par le token « calc ».
$S @factory calc tokens=calc run.sh='(( $# )) && exec <<<"$*"
bc -l'

# manager : découpe l'entrée en segments par token, les empile, puis les dépile ;
# chaque agent répond avec le contexte consolidé des segments suivants.
$S @factory manager env='TOKEN_LEN=4
FORMAT=$'"'"'## %s %s\n%s\n'"'"'' \
run.sh='# ARGS ou stdin → segments « agent<TAB>texte » → pile → CONTEXT → stdout.
shopt -s globstar nullglob
(( $# )) && exec <<<"$*"
export CONTEXT=$(mktemp)
trap '"'"'rm -f "$CONTEXT"'"'"' EXIT
awk -f "$SCRIPT" "$AGENTS"/**/tokens - | tac |
  while IFS=$'"'"'\t'"'"' read -r A T; do printf "$FORMAT" "$A" "$T" "$("$SAUFIA/bin/saufia" "@$A" "$T")" >>"$CONTEXT"; done
cat "$CONTEXT"' \
script.awk='# Fichiers AGENT/tokens (un token par ligne), puis stdin. Un mot dont la tête
# (TOKEN_LEN caractères) est un token ouvre un segment pour cet agent ; le texte
# avant le premier token va à DEFAULT. Émet « agent<TAB>texte » par segment.
function head(w) { return tolower(substr(w, 1, ENVIRON["TOKEN_LEN"])) }
function flush() { if (T != "") print A "\t" T; T = "" }
BEGIN { A = ENVIRON["DEFAULT"] }
FILENAME ~ /\/tokens$/ { f = substr(FILENAME, length(ENVIRON["AGENTS"]) + 2); sub(/\/tokens$/, "", f); AG[head($1)] = f; next }
{ for (i = 1; i <= NF; i++) if (head($i) in AG) { flush(); A = AG[head($i)] } else T = T (T == "" ? "" : " ") $i }
END { flush() }'
