#!/usr/bin/env bash
# stdin = "name [type] [description...]"
# type: script (default) | llm | hybrid
set -euo pipefail
INPUT="$(cat)"
NAME="$(awk '{print $1}' <<< "$INPUT")"
TYPE="$(awk '{print $2}' <<< "$INPUT")"
DESC="$(awk '{\$1=\$2="";print substr(\$0,3)}' <<< "$INPUT")"
TYPE="${TYPE:-script}"
DESC="${DESC:-$NAME}"
DIR="$FACTORY_ROOT/$NAME"
[[ -d "$DIR" ]] && { echo "factory: '$NAME' exists" >&2; exit 1; }
mkdir -p "$DIR"

# triggers from description words
TRIG="$(tr '[:upper:]' '[:lower:]' <<< "$DESC" | tr -cs '[:alnum:]' ' ' | xargs -n1 | head -5 | tr '\n' ' ')"

cat > "$DIR/config" <<CFG
# $NAME — $DESC
TRIGGERS=($(printf '"%s" ' $TRIG))
CFG

case "$TYPE" in
  llm)
    cat > "$DIR/prompt" <<PRM
You are $NAME. $DESC
Shortest correct answer. No preamble.
PRM
    ;;
  hybrid)
    cat > "$DIR/prompt" <<PRM
You are $NAME. $DESC
Shortest correct answer.
PRM
    mkdir -p "$DIR/scripts"
    cat > "$DIR/scripts/run.sh" <<SCR
#!/usr/bin/env bash
input="\$(cat)"
# TODO: implement "$DESC"
printf '%s\n' "\$input"
SCR
    chmod +x "$DIR/scripts/run.sh"
    ;;
  *)
    mkdir -p "$DIR/scripts"
    cat > "$DIR/scripts/run.sh" <<SCR
#!/usr/bin/env bash
# $NAME — $DESC
input="\$(cat)"
# TODO: implement "$DESC"
printf '%s\n' "\$input"
SCR
    chmod +x "$DIR/scripts/run.sh"
    ;;
esac
echo "factory: created $NAME ($TYPE) → $DIR"
