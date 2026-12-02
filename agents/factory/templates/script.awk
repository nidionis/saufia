# PRE, optional PROMPT_CONTEXT file, stdin, and POST.
function emit(f,   line) {
  if (f == "") return
  while ((getline line < f) > 0) print line
  close(f)
}
BEGIN { emit(ENVIRON["PRE"]); emit(ENVIRON["PROMPT_CONTEXT"]) }
{ print }
END { emit(ENVIRON["POST"]) }
