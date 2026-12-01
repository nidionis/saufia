# saufia @factory NAME [RELATIVE_PATH=CONTENT ...]
set -euo pipefail

validate_override() {
  local item=$1 relative_path
  [[ $item == *=* ]] || {
    printf 'factory: expected RELATIVE_PATH=CONTENT, got: %s\n' "$item" >&2
    return 2
  }
  relative_path=${item%%=*}
  [[ $relative_path =~ ^[A-Za-z0-9_.-]+(/[A-Za-z0-9_.-]+)*$ ]] &&
    [[ /$relative_path/ != */../* && /$relative_path/ != */./* ]] || {
      printf 'factory: invalid relative path: %s\n' "$relative_path" >&2
      return 2
    }
}

if (($# == 0)); then
  printf 'usage: saufia @factory NAME [RELATIVE_PATH=CONTENT ...]\n' >&2
  exit 2
fi

NAME=$1
shift
[[ $NAME =~ ^[A-Za-z0-9_-]+(/[A-Za-z0-9_-]+)*$ ]] || {
  printf 'factory: invalid agent path: %s\n' "$NAME" >&2
  exit 2
}
NEW=$AGENTS/$NAME
[[ ! -e $NEW && ! -L $NEW ]] || {
  printf 'factory: agent already exists: @%s\n' "$NAME" >&2
  exit 2
}
[[ -d $TEMPLATE ]] || {
  printf 'factory: template directory not found: %s\n' "$TEMPLATE" >&2
  exit 2
}

for ITEM in "$@"; do
  validate_override "$ITEM"
done

PARENT=$(dirname "$NEW")
mkdir -p "$PARENT"
STAGING=$(mktemp -d "$PARENT/.saufia-agent.XXXXXX")
trap 'rm -rf -- "$STAGING"' EXIT
cp -R "$TEMPLATE/." "$STAGING/"
for ITEM in "$@"; do
  RELATIVE_PATH=${ITEM%%=*}
  FILE=$STAGING/$RELATIVE_PATH
  mkdir -p "$(dirname "$FILE")"
  printf '%s\n' "${ITEM#*=}" >"$FILE"
done
mv -T -- "$STAGING" "$NEW"
trap - EXIT
printf '%s\n' "${NEW#"$AGENTS"/}"
