load_env() {
  local file=$1
  [[ -f $file ]] || return 0
  DIR=${file%/*}
  export DIR
  set -a
  source "$file"
  set +a
}
