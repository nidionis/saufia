#!/usr/bin/env bash
# saufia @factory NOM [CHEMIN=CONTENU ...] : copie TEMPLATE vers AGENTS/NOM,
# puis écrit chaque CONTENU dans AGENTS/NOM/CHEMIN.
set -euo pipefail
NEW=$AGENTS/$1
shift
cp -RT "$TEMPLATE" "$NEW"
for A in "$@"; do
	F=$NEW/${A%%=*};
	mkdir -p "${F%/*}";
	printf '%s\n' "${A#*=}" >"$F";
done
#./bin/saufia @factory concis prompts/system="summerizer" prompts/pre='shortest answer is good answer : '

