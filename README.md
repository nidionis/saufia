# Saufia

Saufia runs small, composable shell agents. Each agent is a directory under
`agents/` with an `env` file and a `run.sh` script. Agents can call one another
through `bin/saufia`; configuration is imported from the project, the agent
defaults, and then the selected agent.

## Run

```bash
printf '%s\n' 'Explain this project' | ./bin/saufia @default
./bin/saufia @default 'Summarize these notes'
```

The default agent sends prompts to Ollama's generate endpoint. Set `MODEL`,
`HOST`, `API`, or `SESSION` in the root `env` file or in your environment.
Each request is saved under `SESSION` with its input, sent request, and raw
response. `jq` and `curl` are required for the default agent.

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
relative to the selected agent directory. No special factory is needed: any
agent can be copied and adapted as a starting point.
