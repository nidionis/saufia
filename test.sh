#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
TMP=$(mktemp -d)
CONTEXT="$TMP/context with spaces"
trap 'rm -rf -- "$TMP"' EXIT

mkdir -p "$TMP/bin" "$CONTEXT/articles/autres" \
  "$CONTEXT/articles/musique" "$CONTEXT/articles/politique" \
  "$CONTEXT/articles/.experiment" "$TMP/fake/bin"

cat > "$TMP/bin/ots" <<'SCRIPT'
#!/usr/bin/env bash
set -euo pipefail
shift 2
cat "$1"
SCRIPT
chmod +x "$TMP/bin/ots"

printf '%s\n' 'culture marker' > "$CONTEXT/articles/autres/Eragon"
printf '%s\n' 'music marker' > "$CONTEXT/articles/musique/Anne_Sylvestre"
printf '%s\n' 'politics marker' > "$CONTEXT/articles/politique/nazis.txt"

for pass in 1 2; do
  PATH="$TMP/bin:$PATH" CONTEXT="$CONTEXT" AGENT_DIR="$ROOT/agents/digester" \
    DIGEST_DIR=.digest ROUTING_FILE=route \
    bash "$ROOT/agents/digester/run.sh" > "$TMP/digester-output"
  test ! -s "$TMP/digester-output"
done

test -f "$CONTEXT/articles/autres/.digest/route"
test -f "$CONTEXT/articles/musique/.digest/route"
test -f "$CONTEXT/articles/politique/.digest/route"
test -f "$CONTEXT/articles/.experiment/.digest/route"
test -L "$CONTEXT/articles/.digest/autres"
test -L "$CONTEXT/articles/.digest/musique"
test -L "$CONTEXT/articles/.digest/politique"
test -f "$CONTEXT/.digest/route"
grep -q 'culture marker' "$CONTEXT/articles/.digest/route"
grep -q 'music marker' "$CONTEXT/articles/.digest/route"
grep -q 'politics marker' "$CONTEXT/articles/.digest/route"
grep -q 'music marker' "$CONTEXT/.digest/route"
[[ $(grep -c 'music marker' "$CONTEXT/.digest/route") == 1 ]]

cat > "$TMP/fake/bin/saufia" <<'SCRIPT'
#!/usr/bin/env bash
set -euo pipefail
query=$2
summary=$(cat)
if [[ $query == music && $summary == *'music marker'* ]]; then
  printf '0.9000\n'
else
  printf '0.1000\n'
fi
SCRIPT
chmod +x "$TMP/fake/bin/saufia"

SAUFIA="$TMP/fake" SEARCH_ROOT="$CONTEXT" DIGEST_DIR=.digest \
  ROUTING_FILE=route COMPARE_AGENT=compare \
  bash "$ROOT/agents/dredger/run.sh" music > "$TMP/result"
grep -Fq "Best context: $CONTEXT/articles/musique/Anne_Sylvestre" "$TMP/result"
grep -q 'music marker' "$TMP/result"

cat > "$TMP/llm" <<'SCRIPT'
#!/usr/bin/env bash
set -euo pipefail
text=$(cat)
if [[ $text == alpha ]]; then
  printf '[1,0]\n'
else
  printf '[0,1]\n'
fi
SCRIPT
chmod +x "$TMP/llm"

if command -v jq >/dev/null 2>&1; then
  same=$(LLM="$TMP/llm" bash "$ROOT/agents/tools/compare/run.sh" alpha alpha)
  different=$(LLM="$TMP/llm" bash "$ROOT/agents/tools/compare/run.sh" alpha beta)
  [[ $same == 1.0000 && $different == 0.0000 ]]
fi

printf 'All tests passed\n'
