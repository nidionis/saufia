#!/usr/bin/env bash
set -euo pipefail

# if (($#)); then text=$*; else text=$(cat); fi
# for trigger in $(grep -oE '@[A-Za-z0-9_/-]+' <<< "$text" | sort -u); do
#   [[ $trigger == @manager ]] && continue
#   result=$(printf '%s\n' "$text" | "$SAUFIA/bin/saufia" "$trigger")
#   text=${text/"$trigger"/"$result"}
# done
# printf '%s\n' "$text" | "$SAUFIA/bin/saufia" "@$FINAL_AGENT"
this agent should be a personality maker / template (since a personality is a methodology to answer) manager since the role is to call and coordonate agents answers.
The template is when finding @<agent_name> select from the next word untill the next PUNCTUATION_CHAR and pass it to the @agent_name . the selected area should be replaced
ex of use :
$RUN @manager "@summarizer '$(cat $STORY)', and let me know who dies" should replace @summarizer '$(cat $STORY)' by what it should do
