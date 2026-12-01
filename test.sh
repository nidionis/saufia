#!/usr/bin/env bash
# Déploie une copie du noyau dans un dossier temporaire, supprimé à la fin.
# Nécessite Ollama sur $HOST pour default et manager.
set -euo pipefail
unset SAUFIA
K=$(dirname "$(realpath "$0")")
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
mkdir "$T/agents"
cp -r "$K"/{bin,deploy.sh} "$T"
cp -r "$K"/agents/{env,factory} "$T/agents"
cd "$T"
./deploy.sh
./bin/saufia @calc "2+3*4"
./bin/saufia @default "ceci est un test"
./bin/saufia @manager "explique le résultat de calc 2+3*4"
