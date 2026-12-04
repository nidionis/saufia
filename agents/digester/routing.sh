#!/usr/bin/bash

: . ./env
echo $ROUTE

F=$1
echo "[$F]" >> $ROUTE
[[ -f $F ]] && $SUMMARIZER $F >> "$ROUTE"
[[ -d $F ]] && $SUMMARIZER $F/$DIGEST_DIR/route >> "$ROUTE"
