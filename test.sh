#!/usr/bin/env bash
# Nécessite Ollama sur $HOST.
set -euo pipefail
cd "$(dirname "$0")"
./bin/saufia @factory default
./bin/saufia @factory concis prompts/system="be concise" prompts/pre='managing $SYSTEM'
./bin/saufia @default "ceci est un test"
./bin/saufia @concis "ceci est un test"
printf '@concis bonjour\nTraduis la réponse ci-dessus en anglais.\n' | ./bin/saufia @default
rm -rf agents/{default,concis}
