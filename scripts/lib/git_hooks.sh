setup_git_hooks() {
	local hooks_dir="$HUB_DIR/.git/hooks"
	[ -d "$hooks_dir" ] || return 0

	cat > "$hooks_dir/post-merge" << 'HOOK'
#!/bin/bash
# post-merge hook — Auto-sync devin-helper content after git pull.
HOOK_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "$HOOK_DIR/../.." && pwd)"
if [ -x "$REPO_DIR/sync.sh" ]; then
	echo "[devin-helper] Auto-syncing after pull..."
	"$REPO_DIR/sync.sh"
else
	echo "[devin-helper] Warning: sync.sh not found or not executable."
fi
HOOK
	chmod +x "$hooks_dir/post-merge"

	cat > "$hooks_dir/pre-commit" << 'HOOK'
#!/bin/bash
# pre-commit hook — Enforce devin-helper contributor guidelines.
HOOK_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "$HOOK_DIR/../.." && pwd)"
if [ -f "$REPO_DIR/scripts/validate.sh" ]; then
	bash "$REPO_DIR/scripts/validate.sh"
else
    echo "[devin-helper] Warning: validate.sh not found — skipping validation."
fi
HOOK
	chmod +x "$hooks_dir/pre-commit"
}
