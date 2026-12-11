---
name: commit-standards
description: Commit message formatting standards. Use when creating commits or PRs to ensure consistent, high-level messages.
---

# Commit Standards

Standards for writing clear, high-level commit messages.

## Format

```
<TASKNUMBER>: <short description>

- <high-level change 1>
- <high-level change 2>
```

## Rules

- First line: task number, colon, short description (under 72 chars)
- Describe WHAT changed and WHY, not HOW
- NO implementation details (no function names, query syntax, line counts)
- NO technical specifics

---

## Good Examples

```
DEF0799890: modify schedule reusability logic

- Changed reusability filtering: inactive schedules with configuration are now excluded
- Active schedules are now prioritized when assigning IPs and subnets
- Added comprehensive tests for reusability scenarios
```

**Why this is good:**
- High-level, describes WHAT and WHY
- No technical implementation details
- Focuses on business logic changes

---

## Bad Examples

```
DEF0799890: modify schedule reusability logic

- Added encoded query to filter non-reusable schedules
- Added orderByDesc('active') to prioritize active schedules
- Added 26 new tests for location-based scenarios
```

**Why this is bad:**
- Implementation details (encoded query, orderByDesc)
- Technical specifics that belong in code
- Line counts don't belong in commit messages
