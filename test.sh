#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
WORK=$(mktemp -d)
CONTEXT="$WORK/context with spaces"
trap 'rm -rf -- "$WORK"' EXIT

mkdir -p "$WORK/bin" "$WORK/fake/bin" \
  "$CONTEXT/articles/autres" "$CONTEXT/articles/musique" \
  "$CONTEXT/articles/politique" "$CONTEXT/articles/.experiment"

cat > "$WORK/bin/ots" <<'SCRIPT'
#!/usr/bin/env bash
set -euo pipefail
shift 2
cat "$1"
SCRIPT
chmod +x "$WORK/bin/ots"

printf '%s\n' 'Eragon culture marker' > "$CONTEXT/articles/autres/Eragon"
printf '%s\n' 'Anne Sylvestre music marker' > "$CONTEXT/articles/musique/Anne_Sylvestre"
printf '%s\n' 'politics marker' > "$CONTEXT/articles/politique/nazis.txt"

for pass in 1 2; do
  PATH="$WORK/bin:$PATH" CONTEXT="$CONTEXT" AGENT_DIR="$ROOT/agents/digester" \
    DIGEST_DIR=.digest ROUTING_FILE=route bash "$ROOT/agents/digester/run.sh" \
    > "$WORK/digester-output"
  test ! -s "$WORK/digester-output"
done

test -f "$CONTEXT/articles/autres/.digest/route"
test -f "$CONTEXT/articles/musique/.digest/route"
test -f "$CONTEXT/articles/politique/.digest/route"
test -f "$CONTEXT/articles/.experiment/.digest/route"
test -L "$CONTEXT/articles/.digest/autres"
test -L "$CONTEXT/articles/.digest/musique"
test -L "$CONTEXT/articles/.digest/politique"
test -f "$CONTEXT/articles/.digest/route"
test -f "$CONTEXT/.digest/route"
grep -q 'Eragon culture marker' "$CONTEXT/articles/.digest/route"
grep -q 'Anne Sylvestre music marker' "$CONTEXT/articles/.digest/route"
grep -q 'politics marker' "$CONTEXT/articles/.digest/route"
[[ $(grep -c 'Anne Sylvestre music marker' "$CONTEXT/articles/.digest/route") == 1 ]]
grep -q 'Anne Sylvestre music marker' "$CONTEXT/.digest/route"

cat > "$WORK/fake/bin/saufia" <<'SCRIPT'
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
chmod +x "$WORK/fake/bin/saufia"

SAUFIA="$WORK/fake" SEARCH_ROOT="$CONTEXT" DIGEST_DIR=.digest \
  ROUTING_FILE=route COMPARE_AGENT=compare \
  bash "$ROOT/agents/dredger/run.sh" music > "$WORK/result"
grep -Fq "Best context: $CONTEXT/articles/musique/Anne_Sylvestre" "$WORK/result"
grep -q 'Anne Sylvestre music marker' "$WORK/result"

printf 'All tests passed\n'
