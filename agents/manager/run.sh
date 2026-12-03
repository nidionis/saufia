#!/usr/bin/env bash
set -euo pipefail

build/have a list
TRIGGERS[$AGENT]
if triggered , call an extractor.sh in the dedicated agent folder
(By default 
select from next triggered word to one of the next STOP_CHARS (",.;?\n\r") in tools/extractor/defaul but a script in the called agent should have priority)

Then call a script $PERSONALITY (a file in $SAUFIA/personality/ folder) using commands type
	$RUN @dredger -> build a $QUERY/context by linking files from $CONTEXT reach (the leaf and the path)

	$RUN @contextualizer (an agent to build that preprompt (prompts/pre) "using thi context : $(find $QUERY/context -type f -exec echo {} && cat {} \;) (use right syntax) the user prompted : " / ) | $RUN @default


