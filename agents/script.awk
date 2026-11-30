BEGIN { system("cat '" PRE "'") }
{ print }
END { fflush(); system("cat '" POST "'") }
