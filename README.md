# saufia

Tout est agent. Un agent = une config bash (`agents/NOM`) qui désigne un
script (`scripts/SCRIPT`). Lancer un agent = charger sa config, sourcer son script.

```bash
saufia NOM [ARGS] < stdin
```

| script    | rôle                                         | config            |
|-----------|----------------------------------------------|-------------------|
| `llm`     | stdin → LLM (API Ollama) → stdout            | `HOST MODEL SYSTEM` |
| `shell`   | stdin → commande → stdout                    | `CMD=(...)`       |
| `manager` | stdin → chaque agent → texte pour l'appelant | `AGENTS=(...) FORMAT` |
| `factory` | stdin (nom + config) → nouvel agent          | `TEMPLATE=(...)`  |

`agent-factory` et `manager-factory` sont eux-mêmes des agents :

```bash
printf 'critique\nSYSTEM="Critique ce texte."\n' | saufia agent-factory
printf 'resume\nSYSTEM="Résume ce texte."\n'     | saufia agent-factory
printf 'equipe\nAGENTS=(resume critique)\n'      | saufia manager-factory
saufia equipe < note.md
```

Règles : une fonction = config + script, au plus une boucle, `read` pour stdin,
listes et variables plutôt que `case`, pas de parsing (JSON délégué à `jq`).
Dépendances : bash, curl, jq. Tests : `./test.sh`.
