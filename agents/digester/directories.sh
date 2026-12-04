#!/usr/bin/env bash
set -euo pipefail
shopt -s dotglob

SRC="$1";
DEST_DIR="${SRC}/$DIGEST_DIR"
mkdir -p $DEST_DIR
for F in $SRC/* ; do
	DEST="$DEST_DIR/${F##*/}"
	if [ "${DEST##*/}" == "$DIGEST_DIR" ] ; then continue ; fi
	if [ -d $F ] ; then
		ln -sfn $F/$DIGEST_DIR $DEST
	else
		#$EXEC @summarizer "$F" > $DEST
		ots -r 2 "$F" > $DEST
	fi
done
