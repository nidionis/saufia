#!/usr/bin/bash

find $AGENTS -regex ".*$1.*" -type d

exit 0

