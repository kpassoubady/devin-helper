#!/bin/bash
#
# sync.sh — Setup prerequisites and sync devin-helper content to Devin IDE.
#
# Usage:
#   ./sync.sh                       # Sync to $WORKSPACE_DIR/.devin
#   ./sync.sh /path/to/.devin       # Sync to a specific target
#
# On every run (idempotent):
#   1. Checks gh CLI is installed — installs via Homebrew on macOS if missing (interactive only)
#   2. Installs post-merge + pre-commit git hooks
#   3. Installs/updates @playwright/mcp via npx (skipped if Node.js is not installed)
#   4. Syncs content to .devin/ target
#
# Idempotent. Preserves local (non-synced) files. Removes stale synced files.

set -euo pipefail

HUB_DIR="$(cd "$(dirname "$0")" && pwd)"
WORKSPACE_DIR="$(cd "$HUB_DIR/.." && pwd)"

# shellcheck source=/dev/null
source "$HUB_DIR/scripts/lib/state.sh"
# shellcheck source=/dev/null
source "$HUB_DIR/scripts/lib/gh.sh"
# shellcheck source=/dev/null
source "$HUB_DIR/scripts/lib/git_hooks.sh"
# shellcheck source=/dev/null
source "$HUB_DIR/scripts/lib/devin.sh"
# shellcheck source=/dev/null
source "$HUB_DIR/scripts/lib/playwright.sh"

DEVIN_TARGETS=()

# Resolve a target path and verify it is inside WORKSPACE_DIR.
resolve_target() {
	local arg="$1"
	local resolved
	if [ -d "$arg" ]; then
		resolved="$(cd "$arg" && pwd)"
	else
		resolved="$(cd "$(dirname "$arg")" 2>/dev/null && pwd)/$(basename "$arg")"
	fi
	if [[ "$resolved" != "$WORKSPACE_DIR"/* ]]; then
		echo "Error: '$arg' resolves to '$resolved', which is outside the workspace ($WORKSPACE_DIR). Skipping." >&2
		return 1
	fi
	echo "$resolved"
}

if [ $# -eq 0 ]; then
	DEVIN_TARGETS+=("$WORKSPACE_DIR/.devin")
else
	for arg in "$@"; do
		resolved=$(resolve_target "$arg") && DEVIN_TARGETS+=("$resolved") || true
	done
fi

setup_gh
setup_git_hooks
setup_playwright

echo "devin-helper sync"
echo "===================="
echo ""

for target in "${DEVIN_TARGETS[@]}"; do
	if [ ! -d "$target" ]; then
		mkdir -p "$target"
	fi
	sync_devin "$target"
	echo ""
done

echo "Done! Created: $CREATED | Updated: $UPDATED | Unchanged: $UNCHANGED | Skipped (local): $SKIPPED | Removed (stale): $STALE"
