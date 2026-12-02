#!/usr/bin/env bash
set -euo pipefail

ROOT=${1:=$PWD}

find $ROOT -maxdepth 2 -type f -exec $SCRIPT {} \;
