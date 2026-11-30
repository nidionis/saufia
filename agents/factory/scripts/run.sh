#!/usr/bin/env bash
set -euo pipefail
INPUT="$(cat)"
NAME="$(awk '{print $1}' <<< "$INPUT")"
TYPE="$(awk '{print $2}' <<< "$INPUT")"
DESC="$(awk '{$1=$2="";print substr($0,3)}' <<< "$INPUT")"
TYPE="${TYPE:-script}"
DESC="${DESC:-$NAME}"
DIR="$FACTORY_ROOT/$NAME"
[[ -d "$DIR" ]] && { echo "factory: '$NAME' exists" >&2; exit 1; }
mkdir -p "$DIR"

TRIG="$(tr '[:upper:]' '[:lower:]' <<< "$DESC" | tr -cs '[:alnum:]' ' ' | xargs -n1 | head -5 | tr '\n' ' ')"

cat > "$DIR/config" <<CFG
# $NAME — $DESC
TRIGGERS=($(printf '"%s" ' $TRIG))
CFG

case "$TYPE" in
  llm)
    printf 'You are %s. %s\nShortest correct answer. No preamble.\n' "$NAME" "$DESC" > "$DIR/prompt"
    ;;
  *)
    mkdir -p "$DIR/scripts"
    cat > "$DIR/scripts/run.sh" <<SCR
#!/usr/bin/env bash
# $NAME — $DESC
# Pipeline: QUESTION → transform → REQUEST → send → ANSWER
HERE="\$(cd "\$(dirname "\${BASH_SOURCE[0]}")/../.." && pwd)"
source "\$HERE/config"
source "\$HERE/lib/core.sh"
source "\$HERE/lib/llm.sh"
source "\$HERE/lib/thought.sh"
Q="\$(thought::question)"
# TODO: transform Q into REQUEST here
llm::build_request "\$Q" "$DESC"
llm::send_request
SCR
    chmod +x "$DIR/scripts/run.sh"
    ;;
esac
echo "factory: created $NAME ($TYPE) → $DIR"
