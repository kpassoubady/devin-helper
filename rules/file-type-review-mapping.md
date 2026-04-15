---
trigger: always_on
---

## File Type to Review Rule Mapping

> **Trigger strategy:** This is the only `always_on` rules file. All other rules use `glob` triggers and load automatically when matching files are open. During workflow-driven reviews (e.g., `/review-pr`), the AI will read the relevant rules files on demand based on the mappings below.

When reviewing or self-reviewing code changes, apply the appropriate rules from `.windsurf/rules/` based on file type:

- **Java files**: Apply the `java-code-style-guide` rules. For performance anti-patterns, also load `rules/performance-best-practices.md`. For security vulnerabilities, also load `rules/security-best-practices.md`.
- **TypeScript files (.ts / .tsx)**: Apply the `code-style-guide-typescript` rules.
- **JavaScript files (.js / .jsx)**: Apply general best practices (Clarity & Maintainability, Performance & Efficiency, Security & Robustness). For performance anti-patterns, load `rules/performance-best-practices.md`. For security vulnerabilities, load `rules/security-best-practices.md`.
- **UI-rendering files** (`.ts`, `.tsx`, `.js`, `.jsx`, `.html`, `.css`, `.scss`): Also apply `accessibility-best-practices`.
- **Ruby files (.rb)**: Apply general best practices. For performance anti-patterns, load `rules/performance-best-practices.md`. For security vulnerabilities, load `rules/security-best-practices.md`.
- **Go files (.go)**: Apply general best practices. For performance anti-patterns, load `rules/performance-best-practices.md`. For security vulnerabilities, load `rules/security-best-practices.md`.
- **Test files** (`.spec.js`, `.spec.ts`, `*_test.go`, `*_test.rb`, `*Test.java`): Verify tests exist for new/modified functionality, are idempotent, and have proper assertions.
- **If no matching rule-set exists** for the file type, apply general best practices (Clarity & Maintainability, Performance & Efficiency, Security & Robustness). Announce to the user that the file was reviewed using general rules.

## Diff Triage Guidance

When reviewing a large diff, **triage by relevance first**:

1. **Focus on logic changes**: source files with business logic, controllers, services, models.
2. **Skip metadata-only changes**: auto-generated files, lock files, timestamps.
3. **Use `git diff --stat`** to identify which files have substantive changes (large diffs) vs trivial changes (1-2 lines).
4. **Prioritize by risk**: DML operations > integration points > business logic > UI changes > configuration.

## Review Findings Format

When reviewing code, report each issue using this format:

```
### Issue [Number]: [Brief Description]

**Location**: [File path and line numbers]
**Severity**: [Critical/Major/Minor/Nitpick]
**Category**: [Functionality/Performance/Security/Coding Standards/Platform Best Practices]

**Description**:
[Detailed description of the issue]

**Suggested solution**:
[Specific recommendation for fixing the issue]
```

### Severity Guidance by File Type

**Java Files:**
- **Critical**: SQL injection, shell injection, hardcoded credentials, path traversal, database query inside a loop
- **Major**: Insecure deserialization, XXE injection, weak cryptography, missing input validation, blocking calls on request threads
- **Minor**: Sensitive data in logs, insecure random, overly permissive CORS, coding standard violations
- **Nitpick**: Style preferences, minor readability improvements

**Ruby Files** *(per-request issues are high-blast-radius at scale)*:
- **Critical**: SQL injection via string interpolation in ActiveRecord, shell injection via backticks/`system()`/`exec()` with unsanitized input, hardcoded credentials, N+1 queries, unbounded `.all`/`.where` without `.limit`
- **Major**: Mass assignment without `permit`, `YAML.load` on untrusted input, missing authentication checks, blocking I/O on request-serving thread, synchronous external HTTP call without timeout
- **Minor**: `rand` used for security tokens (use `SecureRandom`), sensitive data in logs, verbose error responses
- **Nitpick**: Style preferences, naming conventions

**Go Files** *(goroutine leaks and missing deadlines compound at scale)*:
- **Critical**: SQL injection via `fmt.Sprintf` into queries, shell injection via `exec.Command` with unsanitized input, hardcoded credentials, unbounded goroutine spawn in loops, missing `defer resp.Body.Close()`
- **Major**: `InsecureSkipVerify: true` on TLS config, `math/rand` for security tokens, missing `context.WithTimeout` on external calls, missing DB connection pool limit
- **Minor**: Sensitive data in logs, overly permissive CORS headers, panic in exported library functions
- **Nitpick**: Style preferences, error wrapping conventions

**TypeScript/JavaScript Files:**
- **Critical**: Security vulnerabilities (XSS, injection), data loss risks
- **Major**: Performance issues, logic bugs, missing error handling
- **Minor**: Coding standard violations, missing documentation, naming issues
- **Nitpick**: Style preferences, minor readability improvements
