#!/usr/bin/env bash
# ARGS ou stdin → script.awk → lib/llm (prompt système : prompts/system)
set -euo pipefail
#(( $# )) && exec <<<"$*"
SYSTEM=$(<prompts/system)
export SYSTEM
# find a way to Export the whole env by default
# token should be pluririal (a list)
# not REQUEST_HANDLER can be an other agent
awk  -f script.awk | "$REQUEST_HANDLER"
echo agent in :
find "$NEW" -type f
