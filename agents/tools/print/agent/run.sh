#!/usr/bin/bash

find "$AGENTS" -type d -iname "*$1*" -exec cat {} \;
