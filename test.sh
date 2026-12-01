#!/usr/bin/env bash
set -euo pipefail

./bin/saufia @factory default

./bin/saufia @default "ceci est un test"
