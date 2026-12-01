# RUN par défaut : ARGS ou stdin → SCRIPT → REQUEST_HANDLER.
(( $# )) && exec <<<"$*"
awk -f "$SCRIPT" | bash "$REQUEST_HANDLER"
