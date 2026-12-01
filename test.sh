#!/usr/bin/env bash
# Teste une copie du noyau dans un dossier temporaire, supprimé à la fin.
# Nécessite Ollama sur $HOST.
set -euo pipefail
K=$(dirname "$(realpath "$0")")
export SAUFIA=$(mktemp -d)
trap 'rm -rf "$SAUFIA"' EXIT
mkdir "$SAUFIA/agents"
cp -r "$K"/{bin,lib,prompts} "$SAUFIA"
cp -r "$K"/agents/{env,factory} "$SAUFIA/agents"
S=$SAUFIA/bin/saufia
$S @factory default </dev/null
$S @factory concis SYSTEM="summarizer" PRE='shortest answer is good answer :' TOKENS=$'concis\nrésume' </dev/null
$S @default "ceci est un test"
$S @concis "ceci est un test"
$S @default "Traduis en anglais : résume bonjour le monde"
echo MODEL=autre-modele | $S @factory concis/fin >/dev/null
$S @concis/fin "hérite de SYSTEM, écrase MODEL"
