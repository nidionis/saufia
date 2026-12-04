list_models() {
  curl --fail-with-body --silent --show-error "$HOST/api/tags" |
    jq -r '.models[].name'
}
