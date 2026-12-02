# Arguments or stdin -> SCRIPT (PRE, CONTEXT, input, POST) -> Ollama -> stdout.
set -euo pipefail

: . env

CMD="ots -r $RATIO"

if (($#)); then printf '%s\n' "$*" | $CMD # may bug
else $CMD
fi
