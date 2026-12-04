#!/usr/bin/env bash
set -euo pipefail

find $CONTEXT -depth -type d -name $DIGEST_DIR -exec rm -rf {} \; 
find $CONTEXT -depth -type d -exec bash $AGENT_DIR/directories.sh {} \; 

