#!/bin/bash
#
# validate.sh — Standalone validation script enforcing devin-helper contributor guidelines.
#
# Usage:
#   ./validate.sh              # Pre-commit mode: reads staged files from git diff --cached
#   ./validate.sh --stdin      # CI mode: reads file list from stdin line by line
#
# Checks performed:
#   For rules/*.md:
#     1. BLOCK if trigger: always_on and NOT rules/file-type-review-mapping.md
#     2. BLOCK if file size > 10240 bytes (10 KB)
#     3. BLOCK if trigger: glob but no globs: in frontmatter
#   For devin/context/*.md:
#     4. WARN if file contains a ^trigger: line
#   For devin/skills/*/SKILL.md:
#     5. BLOCK if missing description: in frontmatter
#     6. BLOCK if name: does not match the skill directory name
#
# Exit 0 if no errors (warnings are OK), exit 1 if any errors.

ERRORS=()
WARNINGS=()
STAGED_RULES=0
ROUTER_FILE='rules/file-type-review-mapping.md'
MAX_RULES_SIZE=$((10 * 1024))  # 10 KB

_FILES_TMP=$(mktemp)
if [ "${1:-}" = '--stdin' ]; then
    cat /dev/stdin > "$_FILES_TMP"
else
    git diff --cached --name-only > "$_FILES_TMP"
fi

while IFS= read -r file; do
    [ -f "$file" ] || continue

    if [[ "$file" == rules/*.md ]]; then
        STAGED_RULES=$((STAGED_RULES + 1))

        if grep -q "trigger:[[:space:]]*always_on" "$file" && [ "$file" != "$ROUTER_FILE" ]; then
            ERRORS+=("$file: uses 'trigger: always_on' — only allowed for the router file ($ROUTER_FILE). Use 'trigger: glob' instead.")
        fi

        size=$(wc -c < "$file")
        if [ "$size" -gt $MAX_RULES_SIZE ]; then
            kb=$(( size / 1024 ))
            ERRORS+=("$file: ${kb} KB exceeds the 10 KB limit. Consider splitting into smaller files.")
        fi

        if grep -q "trigger:[[:space:]]*glob" "$file" && ! grep -q '^globs:' "$file"; then
            ERRORS+=("$file: has 'trigger: glob' but no 'globs:' field in frontmatter.")
        fi
    fi

    if [[ "$file" == devin/context/*.md ]]; then
        if grep -q '^trigger:' "$file"; then
            WARNINGS+=("$file: context files should not have a 'trigger:' field — they are loaded on demand by skills.")
        fi
    fi

    if [[ "$file" == devin/skills/*/SKILL.md ]]; then
        skill_dir="$(basename "$(dirname "$file")")"
        if ! grep -q '^description:' "$file"; then
            ERRORS+=("$file: missing 'description:' in frontmatter — required for skill discovery.")
        fi
        declared_name=$(grep -m1 '^name:' "$file" | sed 's/^name:[[:space:]]*//')
        if [ -n "$declared_name" ] && [ "$declared_name" != "$skill_dir" ]; then
            ERRORS+=("$file: 'name: $declared_name' does not match its directory 'devin/skills/$skill_dir/'.")
        fi
    fi
done < "$_FILES_TMP"
rm -f "$_FILES_TMP"

if [ ${#ERRORS[@]} -gt 0 ]; then
    echo ''
    echo '[devin-helper] Contributor guideline violations:'
    for e in "${ERRORS[@]}"; do
        echo "  ✗ $e"
    done
fi

if [ ${#WARNINGS[@]} -gt 0 ]; then
    echo ''
    echo '[devin-helper] Contributor guideline warnings:'
    for w in "${WARNINGS[@]}"; do
        echo "  ⚠ $w"
    done
fi

if [ "$STAGED_RULES" -gt 0 ]; then
    echo ''
    echo '[devin-helper] Reminders for staged rules/ files:'
    echo '  · Use narrow globs — match only the file types the rule applies to'
    echo '  · Test your globs — verify the rule loads when expected'
fi

if [ ${#ERRORS[@]} -gt 0 ]; then
    echo ''
    echo '  Fix the above errors before committing.'
    echo "  See 'Guidelines for Contributors' in README.md for details."
    exit 1
fi

exit 0
