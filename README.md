# Saufia

Saufia is a small Bash agent runner. An agent is a directory under `agents/`
with an `env` file and/or a `run.sh`, prompt, or input-formatting script. Agents
can call other agents through `bin/saufia`; `@manager` expands trigger tokens
and sends the resulting request to `@default`.

## Run

```bash
printf '%s\n' 'Explain this repository' | ./bin/saufia @manager
./bin/saufia @summarizer 'Summarize these notes ...'
./bin/saufia @dredger 'What does the project say about configuration?'
```

LLM-backed agents use Ollama's generate endpoint. The defaults are configured
in `agents/env` (`HOST`, `API`, `MODEL`, and `STREAM`); `jq`, `curl`, `awk`,
`bash`, and `rg` are used by the built-ins. The manager and factory can be
tested without Ollama.

## Built-in agent tree

- `factory` copies `factory/templates` into a new agent directory and accepts
  optional `relative/path=content` overrides.
- `manager` finds `@agent` tokens, runs the highest-priority token first
  (descending integer `PRIORITY`, original order on ties), replaces it with the
  agent's result, and recursively expands triggers returned by that agent.
  Active agents form a `SAUFIA_STACK`; cycles and excessive nesting fail
  explicitly. The final expanded request is passed to `FINAL_AGENT` (default:
  `default`).
- `dredger` searches the configured local context directory for query terms,
  then calls `digester`.
- `digester` selects useful facts and calls `summarizer`.
- `summarizer` produces a concise, faithful summary for a downstream agent.
- `default` is the general-purpose final response agent.

The dredger searches `CONTEXT` from the repository-level `env` file by default.
Set `SEARCH_ROOT` in `agents/dredger/env` to use another local knowledge
directory. It returns paths with matching lines to the digesting chain; it
does not crawl the network.

## Agent configuration and factory

Configuration is sourced from the repository `env`, `agents/env`, and then
each `env` file along the selected agent path. Values loaded deeper in the
tree override earlier values. `DIR` names the directory whose `env` is being
loaded. Runtime paths such as `RUN`, `SCRIPT`, `SYSTEM`, `PRE`, and `POST` are
relative to the selected agent directory; absolute paths also work.

An agent's `run.sh` receives arguments or stdin and writes its result to
stdout. A prompt-based agent can use the factory template's `script.awk` to
assemble `PRE`, an optional `PROMPT_CONTEXT` file, input, and `POST` before
sending it to Ollama. `@factory` refuses to overwrite an existing agent:

```bash
./bin/saufia @factory reviewer \
  'prompts/system=Review changes for correctness and clarity.'
```

Factory names and override paths are relative and cannot escape the agent
tree. Generated agents are ignored by Git; the built-in agents and factory
templates are tracked.

## Bash syntax used by the runner

- `set -euo pipefail` enables command-failure propagation, rejects unset
  variables, and makes a pipeline fail if any stage fails.
- `source "$file"` loads shell configuration in the current process so
  overrides are inherited by the selected agent. `set -a` temporarily exports
  assignments made while sourcing these files.
- `[[ ... ]]`, `=~`, and `case` provide Bash tests and path/stack checks without
  spawning external parsers.
- `"$@"` preserves argument boundaries; `"$*"` intentionally joins text
  arguments into one prompt. `$(...)` captures generated text, and
  `<<<"$text"`/here-documents provide shell input without temporary files.
- Arrays and `mapfile` collect trigger tokens. Process substitution
  (`< <(...)`) feeds those tokens into the manager without a temporary file.
- In the manager, a delimiter-wrapped `SAUFIA_STACK` records active agents.
  Each nested invocation receives its parent's stack; a repeated agent on
  that active path is rejected to prevent a recursive loop.

## Tests

Run `./test.sh` for offline tests of the factory, dispatch, priority ordering,
recursive expansion, cycle detection, and local retrieval. It creates and
removes an isolated temporary copy; it does not call Ollama.
