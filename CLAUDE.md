# Project Guidance

AI-ready coding rules and workflows for **Windsurf IDE**.

## Quick Reference

```bash
./sync.sh                          # Sync content to .windsurf/
./scripts/validate.sh              # Validate rules (pre-commit)
./scripts/validate.sh --stdin      # Validate rules (CI mode)
```

## Structure

| Source | Target |
|--------|--------|
| `rules/` | `.windsurf/rules/` |
| `windsurf/context/` | `.windsurf/context/` |
| `windsurf/workflow/` | `.windsurf/workflows/` |

## Rule Authoring

- YAML frontmatter: `trigger: glob` + `globs: [...]`
- Only `file-type-review-mapping.md` may use `trigger: always_on`
- Max size: **10 KB**
- Use `templates/rule.md` for new rules

## Contribution

- **Branches:** `feature/`, `fix/`, `maint/`, `scratch/`
- **Commits:** Conventional Commits (`feat:`, `fix:`, `docs:`, `maint:`)
- **PRs:** to `master` → CI validates → approval required
