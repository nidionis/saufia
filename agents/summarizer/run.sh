#!/usr/bin/env bash
set -euo pipefail

if (($#)); then printf '%s\n' "$*" | awk -f "$SCRIPT"
else awk -f "$SCRIPT"
fi | "$SAUFIA/bin/saufia" @default
