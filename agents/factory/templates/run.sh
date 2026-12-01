#!/usr/bin/bash

: . env
NAME=$DEFAULT
if [[ ${1} -eq @* ]] ; then
	NAME=${1:1:}
	shift
fi

echo "$@" | awk -F script.awk 

exit 0


