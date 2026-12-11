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
| `devin/context/` | `.devin/context/` (reference docs, loaded on demand) |
| `devin/skills/<name>/` | `.devin/skills/<name>/` (SKILL.md, invoked as `/<name>`) |

## Rule Authoring

- YAML frontmatter: `trigger: glob` + `globs: [...]`
- Only `file-type-review-mapping.md` may use `trigger: always_on`
- Max size: **10 KB**
- Use `templates/rule.md` for new rules

## Skill Authoring

- One directory per skill: `devin/skills/<name>/SKILL.md` (`/<name>` slash command)
- `name:` must match the directory; `description:` is required
- Use `templates/skill.md` for new skills

## Contribution

- **Branches:** `feature/`, `fix/`, `maint/`, `scratch/`
- **Commits:** Conventional Commits (`feat:`, `fix:`, `docs:`, `maint:`)
- **PRs:** to `master` → CI validates → approval required
