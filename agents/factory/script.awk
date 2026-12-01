BEGIN {
	system("cat 'prompts/pre'")
}
{ print }
END { fflush(); system("cat 'prompts/post'") }
