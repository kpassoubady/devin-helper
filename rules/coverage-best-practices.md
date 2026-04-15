# Coverage Best Practices

## Coverage Prioritization (Release-Confidence Weighting)

When choosing which files to add tests for, prefer **release-confidence impact** over raw uncovered line count.

### Priority order (highest to lowest)

1. DML risk
	- Code that reads/writes data stores, performs record mutation, or executes queries.
2. Integration points
	- External calls, platform APIs, adapters, serialization/deserialization, and boundary layers.
3. Business logic
	- Core decision-making logic, validations, and domain rules.
4. User-facing behavior
	- UI controllers, request handlers, formatting/mapping logic that affects user-visible outcomes.
5. Change frequency
	- Prefer files with higher recent churn.
	- Recommended heuristic: use last 5 commits (`git log -5`) as a relative signal.
6. Uncovered lines (tiebreaker)
	- Use uncovered lines to break ties once the higher-level risk category is established.

### Notes

- If a repo is multi-language, prioritize risk categories consistently across languages.
- If a file is high-risk but not practically testable in the current harness, mark it SKIP with a concrete reason.

## SKIP Policy (Non-testable / Low-value Coverage)

Mark a file as **SKIP** when adding unit tests is not meaningful or not feasible under the current harness.

### Common SKIP categories

- Orchestrator-only glue
	- Entry points whose primary value is wiring together other building blocks with minimal logic.
- Config-only
	- Pure configuration with no executable logic.
- Generated / vendored
	- Generated sources, vendored libraries, or build artifacts.
- Type definitions / declarations
	- Pure types with no runtime behavior.
- No stable seams
	- Files tightly coupled to runtime/platform without test seams and no safe refactor scope.

### Required SKIP output

For each SKIP file, include:

- The file path
- Category (from above)
- A short reason that is actionable (what would need to change to make it testable)

## Reporting Expectations

A coverage analysis should:

- Provide a prioritized list based on the rubric above
- Include SKIP entries with reasons
- Estimate potential gain per file (if feasible)
