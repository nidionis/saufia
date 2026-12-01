#!/usr/bin/env bash
# Factories, héritage (le plus profond écrase) et manager, sans LLM.
set -euo pipefail

./bin/saufia @factory default

./bin/saufia @default "ceci est un test"
