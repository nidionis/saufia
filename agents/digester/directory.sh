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
HAS_ROUTE_INPUT=false
for F in "$DEST_DIR"/*; do
	[[ ${F##*/} == "$ROUTING_FILE" ]] && continue
	if [[ -f $F || ( -d $F && -f $F/$ROUTING_FILE ) ]]; then
		HAS_ROUTE_INPUT=true
		break
	fi
done

if [[ $HAS_ROUTE_INPUT == true ]]; then
	ots -r 2 <(
		for F in "$DEST_DIR"/*; do
			bash "$AGENT_DIR/routing.sh" "$F"
		done
	) > "$ROUTE"
else
	: > "$ROUTE"
fi
