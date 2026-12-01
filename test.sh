#!/usr/bin/env bash
# Nécessite Ollama sur $HOST. Les agents créés sont ignorés par git.
set -euo pipefail
cd "$(dirname "$0")"
./bin/saufia @factory default
./bin/saufia @factory concis prompts/system="summarizer" \
  prompts/pre='shortest answer is good answer ($SYSTEM) :' env='TOKENS=(concis résume)'
./bin/saufia @default "ceci est un test"
./bin/saufia @concis "ceci est un test"
./bin/saufia @default "Traduis en anglais : résume bonjour le monde"
rm -rf agents/{default,concis}
