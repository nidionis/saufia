#!/usr/bin/env bash
# Factory, template default ("managing $SYSTEM") et héritage, sans LLM (RUN=prompt).
set -euo pipefail
T=$(mktemp -d)
cp -r "$(dirname "$0")"/{bin,lib,agents} "$T"
cd "$T"
./bin/saufia @factory t system="be concise" env="RUN=prompt"
./bin/saufia @factory t/sub prompts/pre="be concise" prompts/post="bye"
./bin/saufia @factory u env="RUN=prompt"
diff <(echo hello | ./bin/saufia @t) <(printf 'managing be concise\nhello\n')
diff <(echo hello | ./bin/saufia @t/sub) <(printf 'be concise\nhello\nbye\n')
diff <(echo hello | ./bin/saufia @u) <(printf 'managing Réponds de façon concise.\nhello\n')
echo OK
