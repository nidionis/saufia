#!/usr/bin/env bash
# Factories, héritage (le plus profond écrase) et manager, sans LLM.
set -euo pipefail
export SAUFIA=$(mktemp -d)
cp -r "$(dirname "$0")"/{bin,lib,agents} "$SAUFIA"
S=$SAUFIA/bin/saufia
printf 'team\nAGENTS=(up rot)\nCMD=(tr a-z A-Z)\n' | "$S" factory/manager
printf 'team/up\nRUN=shell\n' | "$S" factory/agent
printf 'team/rot\nRUN=shell\nCMD=(tr a-z n-za-m)\n' | "$S" factory/agent
mkdir "$SAUFIA/agents/team/up/prompts" && echo "q:" >"$SAUFIA/agents/team/up/prompts/pre"
diff <("$S" team <<<abc) <(printf '## up\nQ:\nABC\n\n## rot\nnop\n\n')
echo OK
