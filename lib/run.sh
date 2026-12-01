# RUN par défaut : ARGS ou stdin → SCRIPT → REQUEST_HANDLER.
# SYSTEM vient de l'env, ou de SYSTEM s'il existe.
(( $# )) && exec <<<"$*"
[[ -f $SYSTEM ]] && SYSTEM=$(<"$SYSTEM")
awk -f "$SCRIPT" | "${REQUEST_HANDLER[@]}"
