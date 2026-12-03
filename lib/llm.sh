Should archive last files in a $SESSION/ folder (mv -a $QUERY/raw $SESSION/HISTORY ? + rm $QUERY/*)
note: $QUERY should be a part of session
Find a command doing that naturally

jq -Rs --arg model "${MODEL:?}" --rawfile system "${SYSTEM:?}" --argjson stream "$STREAM" \
    '{$model, $system, prompt: ., $stream}' | tee $QUERY/sent |
curl --fail-with-body --silent --show-error --no-buffer "$HOST/$API" -d @- | tee $QUERY/raw
