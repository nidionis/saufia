# saufia

Tout est agent. Un agent est un dossier sous `agents/` :

```
AGENT/
  env              config bash (variables, listes)
  prompts/pre      texte émis dans BEGIN
  prompts/post     texte émis dans END
  prompts/system   prompt système
  script.gawk      (ou script.awk) formate stdin en prompt ; system() autorisé
  templates/       agents modèles (copiés par une factory)
  SOUS-AGENT/      agents enfants
```

```bash
saufia chemin/vers/agent < stdin
```

`bin/saufia` charge chaque niveau, de `agents/` jusqu'à l'agent : `env` est
sourcé, puis `prompts/*` et `script.*` sont indexés par nom. Le plus profond
écrase le plus haut. Un import explicite dans un `env` (`. "$D/../x/env"`)
s'applique à sa position. `$D` vaut le dossier en cours de chargement, ce qui
donne une portée aux chemins. Le script formate stdin (`awk -v PRE -v POST`,
l'interpréteur est l'extension), puis le résultat passe à `lib/$RUN`.

| lib       | rôle                                            | config                |
|-----------|-------------------------------------------------|-----------------------|
| `llm`     | prompt → Ollama → stdout                        | `HOST MODEL`, `system` |
| `shell`   | prompt → commande → stdout                      | `CMD=(...)`           |
| `manager` | prompt → chaque sous-agent → texte pour l'appelant | `AGENTS=(...) FORMAT` |
| `factory` | stdin (chemin + env) → copie d'un template      | `TEMPLATES TEMPLATE`  |

Les factories sont des agents : `factory/agent` et `factory/manager` héritent
de `factory/env` (`RUN=factory`, `TEMPLATES=$D/templates`) et ne fixent que
`TEMPLATE`.

```bash
printf 'equipe\nAGENTS=(resume critique)\n' | saufia factory/manager
printf 'equipe/resume\n'                     | saufia factory/agent
printf 'equipe/critique\n'                   | saufia factory/agent
echo "Résume."  > agents/equipe/resume/prompts/system   # (mkdir prompts)
saufia equipe < note.md
```

Les enfants héritent de tout, y compris `RUN` : les templates le redéclarent.
Dépendances : bash, awk/gawk, curl, jq. Tests : `./test.sh`.
