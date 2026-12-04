# Saufia

Saufia runs small, composable shell agents. Each agent is a directory under
`agents/` with an `env` file and a `run.sh` script. Agents can call one another
through `bin/saufia`; configuration is imported from the project, the agent
defaults, and then the selected agent.

## Run

```bash
printf '%s\n' 'Explain this project' | ./bin/saufia @manager
./bin/saufia @default 'Summarize these notes'
./bin/saufia @dredger 'What does the project say about configuration?'
```

`manager` replaces `@agent request` sections (ending at punctuation) with that
agent's result, then calls `FINAL_AGENT` (default: `default`). `digester`
builds bottom-up summaries under `.digest/`, including a `route` summary for
each directory that combines direct file digests and immediate child routes.
`dredger` follows those routes using Ollama embeddings, then returns the best
source file. Build digests before searching with `./bin/saufia @digester ./context`.
The shared `lib/llm.sh` uses per-agent `MODEL`, `API`, `BODY`, and `RESULT`
settings; each agent can change its endpoint and request shape in `env`.

The summarizer builds its prompt with `awk` and a file in
`agents/summarizer/prompts/`; the default coding model is
`qwen2.5-coder:1.5b`. Install models with `ollama pull all-minilm` and
`ollama pull qwen2.5-coder:1.5b`. List installed models with
`./bin/saufia --models`.

Set `MODEL`, `EMBED_MODEL`, `HOST`, `API`, `SESSION`, or `CONTEXT` in the root
`env` file or environment. Override `EMBED_API` for another Ollama embeddings
endpoint. Each LLM request is saved under `SESSION` with its input, sent
request, and raw response. `jq` and `curl` are required for LLM-backed agents.

## Add an agent

Copy any existing agent directory and edit its files:

```bash
cp -R agents/default agents/reviewer
```

An agent's `run.sh` receives command-line arguments or stdin and writes its
result to stdout. Scripts can compose agents by calling the runner:

```bash
result=$(printf '%s' "$input" | "$SAUFIA/bin/saufia" @default)
```

Put agent-specific settings in its `env` file. They override values from the
root `env` and `agents/env`; `RUN` defaults to `run.sh`. `SYSTEM` paths are
relative to the selected agent directory. Copy and adapt any agent as a
template; each `run.sh` can call other agents through `bin/saufia`.
