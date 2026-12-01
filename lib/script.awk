# PRE (BEGIN) + stdin + POST (END), $VAR remplacées par l'environnement.
# Le premier mot dont la tête (TOKEN_LEN caractères) est dans l'index appelle
# l'agent associé avec la suite de la ligne ; sa réponse, précédée de FORMAT,
# remplace cette suite. Désactivé au-delà de MAX_DEPTH.
function expand(s,   o) {
  while (match(s, /\$[A-Za-z_][A-Za-z0-9_]*/)) {
    o = o substr(s, 1, RSTART - 1) ENVIRON[substr(s, RSTART + 1, RLENGTH - 1)]
    s = substr(s, RSTART + RLENGTH)
  }
  return o s
}
function emit(f,   l) { while ((getline l < f) > 0) print expand(l); close(f) }
function head(w) { return tolower(substr(w, 1, ENVIRON["TOKEN_LEN"])) }
function load(cmd,   l, a) {
  while ((cmd | getline l) > 0)
    if (split(l, a, "\t") == 2 && a[2] != ENVIRON["NAME"]) AG[head(a[1])] = a[2]
  close(cmd)
}
function find(   i) { for (i = 1; i <= NF; i++) if (head($i) in AG) return i; return 0 }
function call(i,   p, cmd) {
  p = index($0, $i)
  cmd = "'" ENVIRON["SAUFIA"] "/bin/saufia' '@" AG[head($i)] "'"
  printf "%s", substr($0, 1, p - 1)
  printf ENVIRON["FORMAT"], AG[head($i)]
  fflush()
  print substr($0, p) | cmd
  close(cmd)
}
BEGIN { if (ENVIRON["DEPTH"] + 0 <= ENVIRON["MAX_DEPTH"] + 0) load(ENVIRON["INDEX"]); emit(ENVIRON["PRE"]) }
(i = find()) { call(i); next }
{ print }
END { emit(ENVIRON["POST"]) }
