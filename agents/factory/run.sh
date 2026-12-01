# saufia @factory NOM [VAR=CONTENU ...] [< lignes d'env]
# Copie TEMPLATE vers AGENTS/NOM, ajoute stdin à son env, puis écrit chaque
# CONTENU dans le fichier NOM/VAR et ajoute VAR=$DIR/VAR à l'env.
NEW=$AGENTS/$1
shift
mkdir -p "${NEW%/*}"
cp -RT "$TEMPLATE" "$NEW"
[[ -t 0 ]] || cat >>"$NEW/env"
for A in "$@"; do K=${A%%=*}; printf '%s\n' "${A#*=}" >"$NEW/$K"; echo "$K=\$DIR/$K" >>"$NEW/env"; done
echo agent in :
find "$NEW" -type f
