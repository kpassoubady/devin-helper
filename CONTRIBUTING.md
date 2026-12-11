# Contributing to devin-helper

This guide explains how to add rules, test locally, and how the review process works.

## Repository Structure

```
devin-helper/
  rules/                   Coding standards (.md, YAML frontmatter with glob triggers)
  devin/
    context/               Reference docs loaded on demand by skills (no triggers)
    skills/<name>/         Devin skills — SKILL.md invoked as /<name>
  templates/               Skeleton files for new rules and skills
  sync.sh                  Main entry point — syncs content to .devin/
  scripts/                 Shared script modules
```

---

## How to Add a Rule

Rules encode coding standards for a specific file type. They are loaded on demand via glob triggers — only when a matching file is open in the IDE.

### Step-by-step

1. **Copy the skeleton**

   ```bash
   cp templates/rule.md rules/my-new-rule.md
   ```

2. **Fill in the frontmatter**

   ```yaml
   ---
   trigger: glob
   globs: ["*.js", "*.xml"]
   ---
   ```

   - `trigger` must be `glob`. Only `rules/file-type-review-mapping.md` may use `always_on`.
   - `globs` must list every file extension the rule applies to. Keep it narrow.

3. **Write the rule content**

   Follow the pattern used by existing rules:
   - One `## Section` per concern area.
   - Each rule has: **What**, **Why**, **Example (violation)**, **Example (correct)**.

4. **Check the size constraint**

   Rules files must be under 10 KB (~2,800 tokens):

   ```bash
   wc -c rules/my-new-rule.md
   ```

5. **Register it in the router**

   Open `rules/file-type-review-mapping.md` and add a bullet for the appropriate file type.

### Size and trigger requirements

| Constraint | Value | Enforced by |
|---|---|---|
| Max file size | 10 KB | pre-commit hook |
| `trigger: always_on` | Router file only | pre-commit hook |
| `trigger: glob` must have `globs:` | Required | pre-commit hook |

---

## How to Add a Skill

Skills are Devin's slash commands (they replaced legacy workflow files). Each skill is a directory under `devin/skills/` containing a `SKILL.md`.

### Step-by-step

1. **Copy the skeleton**

   ```bash
   mkdir -p devin/skills/my-skill
   cp templates/skill.md devin/skills/my-skill/SKILL.md
   ```

2. **Fill in the frontmatter**

   ```yaml
   ---
   name: my-skill
   description: What this skill does (shown in slash-command completions)
   ---
   ```

   - `name` must match the directory name — it becomes the `/my-skill` command.
   - `description` is required; the agent uses it to decide when to invoke the skill autonomously.
   - Optional fields: `argument-hint`, `model`, `allowed-tools`, `permissions`, `subagent`, `agent`.

3. **Write the skill body**

   Numbered steps the agent should follow. Reference context files via `.devin/context/<file>.md` paths.

4. **Test locally**

   ```bash
   ./sync.sh   # links devin/skills/my-skill → .devin/skills/my-skill
   ```

   Then invoke `/my-skill` in a Devin session.

---

## Testing Locally

Before opening a PR:

1. **Run sync**

   ```bash
   ./sync.sh
   ```

   Check the output. New files show `CREATED`. Unchanged files show `UNCHANGED`.

2. **Trigger the pre-commit hook**

   Stage your files and commit — the hook will run and report any violations.

---

## Branch Naming

| Purpose | Pattern | Example |
|---|---|---|
| New feature / content | `feature/<name>` | `feature/add-ruby-rules` |
| Quick fix | `fix/<name>` | `fix/glob-pattern` |
| Maintenance | `maint/<name>` | `maint/update-readme` |
| Scratch / exploration | `scratch/<name>` | `scratch/new-rule-draft` |

---

## Commit Style

Use [Conventional Commits](https://www.conventionalcommits.org/):

| Prefix | When to use |
|---|---|
| `feat:` | New rule, context, or skill |
| `fix:` | Bug in existing rule or sync logic |
| `docs:` | README, CONTRIBUTING, context files |
| `maint:` | Infrastructure, hooks, CI, tooling |

Keep the subject line under 72 characters.

---

## PR Process

1. Open a PR from your branch to `master`.
2. The pre-commit hook runs locally and rejects rule violations.
3. CI runs `validate.sh` on changed files.
4. Fill in the PR template.
5. Approval required before merge.

---

## Templates

| Template | Use for |
|---|---|
| `templates/rule.md` | New coding standards rule |
| `templates/skill.md` | New Devin skill (`devin/skills/<name>/SKILL.md`) |

Copy the template and replace placeholder content.
