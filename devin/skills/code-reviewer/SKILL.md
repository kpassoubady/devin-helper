---
name: code-reviewer
description: Quick review of local git diff changes against coding standards. Lightweight, read-only — use before committing.
---

# /code-reviewer

Review local uncommitted changes against the team's coding standards.

## Usage

- `/code-reviewer` — review all unstaged and staged changes
- `/code-reviewer staged` — review only staged changes
- `/code-reviewer path/to/file` — review specific file(s)
- `/code-reviewer branch-name` — review changes vs a branch

---

## Step 1: Gather Changes

Determine what to review based on user input:

```bash
# Default: all changes
git diff
git diff --staged

# Staged only
git diff --staged

# Specific files
git diff -- <files>

# Against branch
git diff <branch>..HEAD
```

Run `git diff --stat` to get file overview.

**Early exit** — if diff is only metadata (lock files, generated files, whitespace):
> "No logic changes detected — only metadata updates. Nothing to review."

---

## Step 2: Classify Changed Files

List all changed files by type using `rules/file-type-review-mapping.md`:

```
Files to review:
  - path/to/File.java → java-code-style-guide
  - path/to/script.ts → code-style-guide-typescript
  - path/to/Component.tsx → code-style-guide-typescript + accessibility-best-practices
  - path/to/Module.spec.js → coverage-best-practices
```

---

## Step 3: Review Against Rules

For each file, review against the applicable rules from `rules/`:

- **Java files**: `java-code-style-guide.md`
- **TypeScript/TSX**: `code-style-guide-typescript.md`, `accessibility-best-practices.md`
- **Server-side (Java/Ruby/Go)**: `security-best-practices.md`, `performance-best-practices.md`
- **Test files**: `coverage-best-practices.md`

Focus on:
1. Logic changes (not metadata)
2. Risk priority: DML > integrations > business logic > UI > config

---

## Step 4: Report Findings

Format each finding:

```
### Issue [N]
**Location**: path/to/file.java:42
**Severity**: Critical | Major | Minor | Nitpick
**Category**: Security | Performance | Style | Logic
**Description**: What's wrong
**Suggested fix**: How to fix it
```

---

## Step 5: Summary

```
## Review Summary

Files reviewed: [N]
Findings: [N] Critical | [N] Major | [N] Minor | [N] Nitpick

Recommendation: [Ready to commit / Address issues first]
```

If no issues:
```
## Review Summary

Files reviewed: [N]
No issues found. Changes look good — ready to commit.
```

---

## Notes

- This workflow is **read-only** — no files are modified
- Keep reviews focused on the diff, not unrelated files
- For full PR reviews (after pushing), use `/review-pr` instead
