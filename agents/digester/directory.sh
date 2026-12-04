#!/usr/bin/env bash
set -euo pipefail
shopt -s dotglob
shopt -s nullglob

SRC=$1
DEST_DIR="${SRC}/$DIGEST_DIR"
ROUTING_FILE=${ROUTING_FILE:-route}
mkdir -p "$DEST_DIR"

for F in "$SRC"/*; do
	[[ ${F##*/} == "$DIGEST_DIR" ]] && continue
	DEST="$DEST_DIR/${F##*/}"
	if [[ -d $F ]]; then
		ln -sfn "$F/$DIGEST_DIR" "$DEST"
	else
		ots -r 2 "$F" > "$DEST"
	fi
done

ROUTE="$DEST_DIR/$ROUTING_FILE"
ROUTE_INPUT=$(mktemp)
ROUTE_OUTPUT=
trap 'rm -f "$ROUTE_INPUT" ${ROUTE_OUTPUT:+"$ROUTE_OUTPUT"}' EXIT

export ROUTE ROUTE_INPUT ROUTING_FILE
find "$DEST_DIR" -mindepth 1 -maxdepth 1 -exec bash "$AGENT_DIR/routing.sh" {} \;

ROUTE_OUTPUT=$(mktemp "$DEST_DIR/.${ROUTING_FILE}.XXXXXX")
if [[ -s $ROUTE_INPUT ]]; then
	ots -r 2 "$ROUTE_INPUT" > "$ROUTE_OUTPUT"
fi
mv "$ROUTE_OUTPUT" "$ROUTE"
