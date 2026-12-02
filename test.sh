#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
TEMP_ROOT=$(mktemp -d)
trap 'rm -rf -- "$TEMP_ROOT"' EXIT
cp -R "$ROOT/bin" "$ROOT/agents" "$ROOT/env" "$TEMP_ROOT/"
BIN=$TEMP_ROOT/bin/saufia
cat >"$TEMP_ROOT/agents/default/run.sh" <<'RUN'
if (($#)); then
  printf '%s\n' "$*"
else
  cat
fi
RUN
cat >"$TEMP_ROOT/agents/summarizer/run.sh" <<'RUN'
cat
RUN
mkdir -p "$TEMP_ROOT/context"
printf 'Saufia context test evidence for retrieval.\n' >"$TEMP_ROOT/context/notes.txt"

"$BIN" @factory low \
  'run.sh=printf low >> "$SAUFIA/trace"; printf LOW' \
  'env=PRIORITY=1' >/dev/null
"$BIN" @factory high \
  'run.sh=printf high >> "$SAUFIA/trace"; printf HIGH' \
  'env=PRIORITY=20' >/dev/null
"$BIN" @factory leaf 'run.sh=printf LEAF' >/dev/null
"$BIN" @factory recurse 'run.sh=printf @leaf' >/dev/null
"$BIN" @factory cycle 'run.sh=printf @cycle' >/dev/null
"$BIN" @factory group 'run.sh=printf PARENT' 'env=PRIORITY=5' >/dev/null
"$BIN" @factory group/child 'run.sh=printf CHILD' 'env=PRIORITY=7' >/dev/null

[[ $("$BIN" --priority @high) == 20 ]]
[[ $("$BIN" --priority @group) == 5 ]]
[[ $("$BIN" --priority @group/child) == 7 ]]
[[ $("$BIN" @default 'plain input') == 'plain input' ]]
[[ $("$BIN" @group/child) == CHILD ]]
PROMPT=$(cd "$TEMP_ROOT/agents/default" &&
  PRE=./prompts/pre POST=./prompts/post PROMPT_CONTEXT= \
    CONTEXT="$TEMP_ROOT/context" awk -f ./script.awk <<< 'prompt input')
[[ $PROMPT == *'prompt input'* ]]

OUTPUT=$("$BIN" @manager 'Start @low then @high')
[[ $OUTPUT == *LOW* && $OUTPUT == *HIGH* ]]
[[ $(cat "$TEMP_ROOT/trace") == highlow ]]

OUTPUT=$("$BIN" @manager 'Use @recurse now')
[[ $OUTPUT == *LEAF* ]]

OUTPUT=$("$BIN" @dredger 'Saufia context test')
[[ $OUTPUT == *'notes.txt'* && $OUTPUT == *evidence* ]]

if "$BIN" @manager '@cycle' >"$TEMP_ROOT/cycle.out" 2>"$TEMP_ROOT/cycle.err"; then
  printf 'expected recursive trigger cycle to fail\n' >&2
  exit 1
fi
grep -q 'recursive trigger cycle' "$TEMP_ROOT/cycle.err"

if "$BIN" @factory default >/dev/null 2>&1; then
  printf 'expected factory to refuse overwriting an agent\n' >&2
  exit 1
fi
if "$BIN" @factory ../escape >/dev/null 2>&1; then
  printf 'expected factory to reject an escaping agent path\n' >&2
  exit 1
fi
if "$BIN" @factory invalid '../escape=bad' >/dev/null 2>&1; then
  printf 'expected factory to reject an escaping override path\n' >&2
  exit 1
fi
[[ ! -e $TEMP_ROOT/agents/invalid ]]
if "$BIN" @manager '@missing' >/dev/null 2>"$TEMP_ROOT/missing.err"; then
  printf 'expected unknown manager trigger to fail\n' >&2
  exit 1
fi

for file in \
  "$BIN" \
  "$TEMP_ROOT/agents/factory/run.sh" \
  "$TEMP_ROOT/agents/manager/run.sh" \
  "$TEMP_ROOT/agents/dredger/run.sh" \
  "$TEMP_ROOT/agents/digester/run.sh" \
  "$TEMP_ROOT/agents/default/run.sh" \
  "$TEMP_ROOT/agents/summarizer/run.sh"; do
  bash -n "$file"
done

printf 'All offline tests passed.\n'
