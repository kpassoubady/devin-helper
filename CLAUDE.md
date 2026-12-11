# Project Guidance

AI-ready coding rules and workflows for **Devin IDE**.

## Quick Reference

```bash
./sync.sh                          # Sync content to .devin/
./scripts/validate.sh              # Validate rules (pre-commit)
./scripts/validate.sh --stdin      # Validate rules (CI mode)
```

## Structure

| Source | Target |
|--------|--------|
| `rules/` | `.devin/rules/` |
| `devin/context/` | `.devin/context/` |
| `devin/workflow/` | `.devin/workflows/` |

## Rule Authoring

- YAML frontmatter: `trigger: glob` + `globs: [...]`
- Only `file-type-review-mapping.md` may use `trigger: always_on`
- Max size: **10 KB**
- Use `templates/rule.md` for new rules

## Contribution

- **Branches:** `feature/`, `fix/`, `maint/`, `scratch/`
- **Commits:** Conventional Commits (`feat:`, `fix:`, `docs:`, `maint:`)
- **PRs:** to `master` → CI validates → approval required
