# RUN par défaut : ARGS ou stdin → SCRIPT → REQUEST_HANDLER.
# SYSTEM vient de l'env, ou de SYSTEM_FILE s'il existe.
(( $# )) && exec <<<"$*"
[[ -f $SYSTEM_FILE ]] && SYSTEM=$(<"$SYSTEM_FILE")
awk -f "$SCRIPT" | "${REQUEST_HANDLER[@]}"
