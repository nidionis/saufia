# saufia

Tout est agent. Un agent est un dossier sous `agents/` :

```
AGENT/
  env              config bash (exportée)
  system           prompt système ($SYSTEM)
  prompts/pre      émis dans BEGIN ($VAR remplacées)
  prompts/post     émis dans END
  script.awk       (ou script.gawk) formate stdin ; system() autorisé
  SOUS-AGENT/      agents enfants
```

```bash
saufia @chemin/agent [ARGS] < stdin
```

`bin/saufia` charge chaque niveau, de `agents/` jusqu'à l'agent. Le plus
profond écrase le plus haut, et un import explicite dans un `env` s'applique à
sa position (`$D` = dossier en cours de chargement). Puis il lance `lib/$RUN`.

| lib       | rôle                                         |
|-----------|----------------------------------------------|
| `prompt`  | stdin → prompt formaté                       |
| `llm`     | prompt → Ollama (`HOST MODEL`, `system`)     |
| `factory` | copie `TEMPLATE` et écrit `CHEMIN=CONTENU`   |

Agents fournis : `default` (template : `pre` = `managing $SYSTEM`) et
`factory` (le seul manager, qui crée les autres agents).

```bash
./bin/saufia @factory resume system="Résume." prompts/pre="be concise"
./bin/saufia @resume < note.md
```

Dépendances : bash, awk, curl, jq. Tests : `./test.sh`.
