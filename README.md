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

- `manager` finds `@agent` tokens
  replaces it with the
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
reimplement @factory the simplest way possible

Factory names and override paths are relative and cannot escape the agent
tree. Generated agents are ignored by Git; the built-in agents and factory
templates are tracked.

