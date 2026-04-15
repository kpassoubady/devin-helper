## windsurf-helper

A generic content repository containing AI-ready coding rules, context, and workflows for the **Windsurf IDE**. Provides coding standards, review guidance, and development workflows that work for any project.

## Pre-Requisites

1. **Windsurf** installed with your repos in a workspace.

Everything else (GitHub CLI, Playwright MCP, git hooks) is handled automatically by `sync.sh`.

## Quick Setup

```bash
./sync.sh
```

On every run it will:
1. Check `gh` is installed — installs via Homebrew on macOS if missing
2. Install post-merge + pre-commit git hooks
3. Install @playwright/mcp via npx (if Node.js is available)
4. Sync rules, context, and workflows to `.windsurf/`

## Repository Structure

```
windsurf-helper/
  rules/              Coding standards (YAML frontmatter with glob triggers)
  windsurf/
    context/          Reference docs loaded on demand by workflows
    workflow/         Windsurf slash commands
  templates/
    rule.md           Skeleton for new rules
  scripts/
    validate.sh       Pre-commit and CI validation
    lib/              Shared script modules
  sync.sh             Main entry point
```

## Rules

| Rule | Trigger | Applies to |
|------|---------|------------|
| **[file-type-review-mapping.md](rules/file-type-review-mapping.md)** | `always_on` | Router — maps file types to review rules |
| **[java-code-style-guide.md](rules/java-code-style-guide.md)** | `glob` | `*.java` |
| **[code-style-guide-typescript.md](rules/code-style-guide-typescript.md)** | `glob` | `*.ts`, `*.tsx` |
| **[accessibility-best-practices.md](rules/accessibility-best-practices.md)** | `glob` | UI rendering files |
| **[performance-best-practices.md](rules/performance-best-practices.md)** | `glob` | Java, Ruby, Go |
| **[security-best-practices.md](rules/security-best-practices.md)** | `glob` | Java, Ruby, Go |
| **[coverage-best-practices.md](rules/coverage-best-practices.md)** | `glob` | Test files |
| **[defect-fix-discipline.md](rules/defect-fix-discipline.md)** | `glob` | `*.js`, `*.ts`, `*.java`, `*.rb`, `*.go` |
| **[model-selection-strategy.md](rules/model-selection-strategy.md)** | `glob` | Agent/rule files |
| **[rule-agent-optimization.md](rules/rule-agent-optimization.md)** | `glob` | Rule/agent files |
| **[continuous-improvement.md](rules/continuous-improvement.md)** | `glob` | All |
| **[mcp-safety.md](rules/mcp-safety.md)** | `glob` | MCP operations |
| **[thumb-rules.md](rules/thumb-rules.md)** | `glob` | All |
| **[response-efficiency.md](rules/response-efficiency.md)** | `glob` | All |
| **[git-no-co-author.md](rules/git-no-co-author.md)** | `glob` | Code files |

## Workflows

| Workflow | Description |
|----------|-------------|
| **[review-pr.md](windsurf/workflow/review-pr.md)** | Review a pull request against coding standards |
| **[increase-coverage.md](windsurf/workflow/increase-coverage.md)** | Increase test coverage toward a target |
| **[pr-resolve-comments.md](windsurf/workflow/pr-resolve-comments.md)** | Resolve PR review comments |
| **[code-reviewer.md](windsurf/workflow/code-reviewer.md)** | Quick review of local git diff before committing |

## Context Files

| Context | Description |
|---------|-------------|
| **[commit-standards.md](windsurf/context/commit-standards.md)** | Commit message format with good/bad examples |
| **[dev-workflow.md](windsurf/context/dev-workflow.md)** | TDD state machine for development workflow |
| **[root-cause-verification-techniques.md](windsurf/context/root-cause-verification-techniques.md)** | Techniques for verifying root cause of issues |

## Trigger Strategy

To keep the AI context window lightweight:

- **Only 1 file is `always_on`**: `file-type-review-mapping.md` — acts as a router for file-type-specific rules.
- **All other rules use `glob` triggers**: Loaded automatically when matching files are open.
- **Context files have no triggers**: Loaded on demand by workflows.
- **Workflows activate via slash commands**.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for how to add rules, test locally, and submit PRs.
