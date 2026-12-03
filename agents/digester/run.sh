#!/usr/bin/env bash
set -euo pipefail

shift # @digester
# simplify and make this script available
# scripts should be in separated files
# The goal is to summurize from leaves to root
# doing that way make summarization from lowest context to a larger encyclopedy
# dotfiles will be used by 

NODE="$1"
DOTFILE_DIR=".digest"

find "$NODE" -type f ! -path "*/$DOTFILE_DIR/*" -exec bash -c '
    file="$1"
    dir="$(dirname "$file")"
    base="$(basename "$file")"
    mkdir -p "$dir/$DOTFILE_DIR"
    summarizer "$file" "$dir/$DOTFILE_DIR/${base}.summary"
' _ {} \;

find "$NODE" -depth -type d ! -name "$DOTFILE_DIR" -exec bash -c '
    dir="$1"
    dotdir="$dir/$DOTFILE_DIR"
    dirname="$(basename "$dir")"

    # Collect all child summaries (file summaries + subdirectory summaries)
    if [ -d "$dotdir" ] && [ "$(ls -A "$dotdir" 2>/dev/null)" ]; then
        combined="$(cat "$dotdir"/*.summary 2>/dev/null)"
        summarizer "$combined" "$dotdir/${dirname}.summary"
    fi
' _ {} \;
