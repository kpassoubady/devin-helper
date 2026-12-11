---
name: perf-audit
description: Full-repo performance audit. Discovers all performance-sensitive files (JS, Java, Ruby, Go), analyzes them in parallel batches, and produces a prioritized hotspot report.
---

# /perf-audit

Full-repo performance audit across all JS, Java, Ruby, and Go files.

## Usage

- `/perf-audit` — audit all performance-sensitive files in the current repository
- `/perf-audit src/` — audit a specific subdirectory only
- `/perf-audit java-only` — audit only Java files
- `/perf-audit src/ ruby-only` — audit Ruby files under `src/`
- `/perf-audit go-only` — audit only Go files

Reads **entire files** (not just diffs). Use this for a codebase-wide health check, not for reviewing changes. For diff-based review, use `/code-reviewer` or `/review-pr` instead.

---

## Step 1: Discover Files

Find all performance-sensitive files in scope:

```bash
# All languages
fd -e js -e ts -e java -e rb -e go

# Language-specific
fd -e java   # java-only
fd -e rb     # ruby-only
fd -e go     # go-only
fd -e js -e ts  # js-only
```

Exclude: `node_modules/`, `vendor/`, `build/`, `dist/`, generated files.

---

## Step 2: Batch Analysis

Process files in parallel batches (5-10 files per batch). For each file, analyze:

### JavaScript/TypeScript
- Synchronous operations in async contexts
- Memory leaks (event listeners, closures, large arrays)
- N+1 patterns in data fetching
- Unbounded loops/recursion
- Large bundle imports

### Java
- N+1 queries in loops
- Missing connection pool limits
- Unbounded collections
- Synchronization bottlenecks
- Missing pagination

### Ruby
- N+1 queries (use `bullet` patterns)
- Missing eager loading
- Heavy computations in views
- Missing database indexes (query patterns)
- Memory bloat in controllers

### Go
- Goroutine leaks (missing context cancellation)
- Missing timeouts on HTTP clients
- Unbuffered channels in hot paths
- Missing connection pooling
- Race conditions (shared state)

---

## Step 3: Classify Findings

Rank each finding by severity:

| Severity | Criteria |
|----------|----------|
| **Critical** | Production outage risk, data loss, security |
| **Major** | Significant performance degradation, resource leaks |
| **Minor** | Suboptimal patterns, tech debt |

---

## Step 4: Hotspot Map

Generate directory/file heat map:

```
Hotspot Map:
  src/api/          [████████░░] 8 issues (3 Critical, 5 Major)
  src/services/     [███░░░░░░░] 3 issues (1 Critical, 2 Minor)
  src/utils/        [█░░░░░░░░░] 1 issue (1 Minor)
```

---

## Step 5: Systemic Patterns

Detect same anti-pattern in 3+ files → escalate to team-level fix recommendation:

```
Systemic Issue: N+1 queries detected in 5 files
  - src/api/users.java:45
  - src/api/orders.java:78
  - src/api/products.java:23
  ...
Recommendation: Implement batch loading utility or ORM eager loading convention
```

---

## Step 6: Report Output

Write report to `claude-agents-output/perf-audit-<date>/perf-audit-report.md`:

```markdown
# Performance Audit Report

**Date:** YYYY-MM-DD
**Scope:** [directory or full repo]
**Files analyzed:** N

## Summary
- Critical: N
- Major: N
- Minor: N

## Hotspot Map
[generated map]

## Systemic Issues
[patterns across files]

## All Findings
[sorted by severity, then file]

## Recommendations
[prioritized action items]
```
