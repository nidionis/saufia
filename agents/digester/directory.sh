#!/usr/bin/env bash
set -euo pipefail
shopt -s dotglob

SRC="$1";
DEST_DIR="${SRC}/$DIGEST_DIR"
SUMMARIZER="ots -r 2"
#SUMMARIZER="$EXEC @summarizer "$(cat $F)"

mkdir -p $DEST_DIR

for F in $SRC/* ; do
	DEST="$DEST_DIR/${F##*/}"
	if [ "${DEST##*/}" == "$DIGEST_DIR" ] ; then continue ; fi
	if [ -d $F ] ; then
		ln -sfn $F/$DIGEST_DIR $DEST
	else
		$SUMMARIZER "$F" > $DEST
	fi
done

ROUTE=${ROUTE:-$DEST_DIR/route}
rm -f $ROUTE

export ROUTE SUMMARIZER
find $DEST_DIR -depth -exec bash ./routing.sh {} \;
