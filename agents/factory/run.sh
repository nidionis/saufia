#!/usr/bin/env bash
# saufia @factory NOM [CHEMIN=CONTENU ...] : copie TEMPLATE vers AGENTS/NOM,
# puis écrit chaque CONTENU dans AGENTS/NOM/CHEMIN.
NEW=$AGENTS/$1
shift
mkdir -p "${NEW%/*}"
cp -RT "$TEMPLATE" "$NEW"
for A in "$@"; do F=$NEW/${A%%=*}; mkdir -p "${F%/*}"; printf '%s\n' "${A#*=}" >"$F"; done
echo agent in :
find "$NEW" -type f
