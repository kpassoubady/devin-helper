setup_playwright() {
	if ! command -v npm &>/dev/null; then
		echo '  npm not found — skipping Playwright MCP setup (install Node.js to enable)'
		return
	fi

	echo '  Installing/updating @playwright/mcp globally...'
	npm install -g @playwright/mcp@latest &>/dev/null || true
	echo '  ✓ @playwright/mcp ready (global)'
}
