#!/usr/bin/env bash
set -euo pipefail

root=${1:-$CONTEXT}
bash "$AGENT_DIR/files.sh" "$root"
bash "$AGENT_DIR/directories.sh" "$root"
