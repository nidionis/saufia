#!/usr/bin/env bash
set -euo pipefail

find "$CONTEXT" -depth -type d -name "$DIGEST_DIR" -exec rm -rf -- {} +

mapfile -d '' -t DIRECTORIES < <(
	find "$CONTEXT" -depth -type d ! -name "$DIGEST_DIR" -print0
)

for DIR in "${DIRECTORIES[@]}"; do
	bash "$AGENT_DIR/directory.sh" "$DIR"
done

