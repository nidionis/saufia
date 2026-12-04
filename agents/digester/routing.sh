#!/usr/bin/env bash
set -euo pipefail

F=$1
[[ ${F##*/} == "$ROUTING_FILE" ]] && exit 0

if [[ -f $F ]]; then
	printf '\n[%s]\n' "${F##*/}" >> "$ROUTE_INPUT"
	cat "$F" >> "$ROUTE_INPUT"
elif [[ -d $F && -f $F/$ROUTING_FILE ]]; then
	printf '\n[%s/%s]\n' "${F##*/}" "$ROUTING_FILE" >> "$ROUTE_INPUT"
	cat "$F/$ROUTING_FILE" >> "$ROUTE_INPUT"
fi
