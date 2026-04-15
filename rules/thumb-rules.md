# Thumb Rules

Personal engineering rules — preferences, shortcuts, and hard-won lessons.
These apply across all commands and sessions.

<!-- Add your rules below. Group them by topic. -->

## Testing

- Always think from a **real end-user journey perspective (E2E)** — NOT component-level or code-coverage tests — unless explicitly asked otherwise.

## Git

- **Never auto-commit.** Always `git add` (stage) changes only. The user will review and commit when ready. This applies to ALL skills — automate-test, code-review, team-setup, etc.

## Code Generation

- Before writing code that calls APIs or SDK methods, **ALWAYS check the actual repository for available methods first**. Never fabricate or assume API signatures exist.
- **Prefer Node.js over Python/bash for repo tooling** — Node.js is already a required dependency (MCP server), JSON is native, and `npm run setup` is cleaner than shell scripts with embedded Python.

## Interaction Style

- When the user provides a detailed scenario or specification, **act on it immediately** — do NOT ask clarifying questions about information already provided.

## Learning & Documentation

- Whenever there is a **new learning** during a session — a pattern discovered, a debugging insight, a correction, a workaround, a preference confirmed — consider documenting it.
- Learnings worth saving: resolution patterns, effective query strategies, product-specific shortcuts, codebase conventions, user preferences confirmed across interactions.
- Consider adding valuable patterns to `windsurf/context/` files or creating new rules.
