# pre avant, post après ($VAR remplacées par l'environnement).
# Une ligne qui commence par TOKEN (@agent ...) appelle cet agent :
# sa réponse, précédée de FORMAT, remplace la ligne dans le prompt.
function expand(s,   o) {
  while (match(s, /\$[A-Za-z_][A-Za-z0-9_]*/)) {
    o = o substr(s, 1, RSTART - 1) ENVIRON[substr(s, RSTART + 1, RLENGTH - 1)]
    s = substr(s, RSTART + RLENGTH)
  }
  return o s
}
function emit(f,   l) { while ((getline l < f) > 0) print expand(l) }
BEGIN { emit("prompts/pre") }
$1 ~ TOKEN { printf FORMAT, $1; fflush(); system(SAUFIA "/bin/saufia " $0); next }
{ print }
END { emit("prompts/post") }
