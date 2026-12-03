BEGIN {
  while ((getline line < ENVIRON["PROMPT"]) > 0) print line
  close(ENVIRON["PROMPT"])
}
{ print }
