# PRE, puis le CONTEXT fourni par un manager (s'il existe), stdin, puis POST.
function emit(f,   l) { while ((getline l < f) > 0) print l; close(f) }
BEGIN { emit(ENVIRON["PRE"]); emit(ENVIRON["CONTEXT"]) }
{ print }
END { emit(ENVIRON["POST"]) }
