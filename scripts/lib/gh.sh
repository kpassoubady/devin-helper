setup_gh() {
	local interactive=false
	[ -t 1 ] && interactive=true

	if ! command -v gh &>/dev/null; then
		if $interactive; then
			if command -v brew &>/dev/null; then
				echo '  gh not found — installing via Homebrew...'
				brew install gh
			else
				echo '  gh not found. Install from https://cli.github.com then re-run.'
				exit 1
			fi
		fi
	fi
}
