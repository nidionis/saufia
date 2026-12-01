# Formate stdin : PRE avant, POST après, $VAR remplacé par l'environnement.
function expand(s,   o) {
  while (match(s, /\$[A-Za-z_][A-Za-z0-9_]*/)) {
    o = o substr(s, 1, RSTART - 1) ENVIRON[substr(s, RSTART + 1, RLENGTH - 1)]
    s = substr(s, RSTART + RLENGTH)
  }
  return o s
}
function emit(f,   l) { while ((getline l < f) > 0) print expand(l) }
BEGIN { emit(PRE) }
{ print }
END { emit(POST) }
