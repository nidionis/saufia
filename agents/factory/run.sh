#!/usr/bin/bash

: . env
NAME=$DEFAULT
if [[ ${1} -eq @* ]] ; then
	NAME=${1:1:}
	shift
fi

cp -R $FACTORY $TARGET/$NAME
echo modify :
find $TARGET/$NAME -type f

exit 0


