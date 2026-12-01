BEGIN { system("cat pre") }
{ /$TOKENS/ system(extract text and call agent) }
END { fflush(); system("cat post) }
