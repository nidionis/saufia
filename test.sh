#!/usr/bin/env bash
# Teste factories + manager sans LLM, dans un dossier temporaire.
set -euo pipefail
export SAUFIA=$(mktemp -d)
cp -r "$(dirname "$0")"/{bin,agents,scripts} "$SAUFIA"
S=$SAUFIA/bin/saufia
printf 'up\nSCRIPT=shell\nCMD=(tr a-z A-Z)\n' | "$S" agent-factory
printf 'rot\nSCRIPT=shell\nCMD=(tr a-z n-za-m)\n' | "$S" agent-factory
printf 'team\nAGENTS=(up rot)\n' | "$S" manager-factory
printf 'boss\nAGENTS=(team)\n' | "$S" manager-factory
diff <("$S" boss <<<abc) <(printf '## team\n## up\nABC\n\n## rot\nnop\n\n')
echo OK
