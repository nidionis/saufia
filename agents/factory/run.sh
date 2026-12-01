#!/usr/bin/env bash
# saufia @factory NOM [CHEMIN=CONTENU ...] : copie TEMPLATE vers TARGET/NOM,
# puis écrit chaque CONTENU dans TARGET/NOM/CHEMIN.
set -euo pipefail
NEW=$TARGET/$1
shift
cp -RT "$TEMPLATE" "$NEW"
for A in "$@"; do F=$NEW/${A%%=*}; mkdir -p "${F%/*}"; printf '%s\n' "${A#*=}" >"$F"; done
echo modify :
find "$NEW" -type f
