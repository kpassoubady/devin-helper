---
description: Analyze test coverage and generate quality tests to increase it
---

# Increase Test Coverage Workflow

This workflow analyzes a project's current test coverage, identifies the highest-impact files to test, and generates quality unit tests to reach a target coverage percentage.

## Prerequisites
- The `unit-test` rules in `.windsurf/rules/` are loaded (they enforce test quality and code issue identification)
- If the project does not have a test framework, this workflow will set one up (see Step 2)
- For multi-language projects, each language's test framework must be detected and run independently (see Step 2)

## Step 0: Log Workflow Start

// turbo
```bash
bash .windsurf/hooks/log-workflow.sh workflow_start increase-coverage
```

## Step 1: Identify the Project

1. Obtain the project path from the user. If not provided, use the nearest `package.json` relative to the active file.
2. **Validate the target value**: If the requested increase is 0 or negative, inform the user and stop:
   ```
   ✗ Invalid target: +[X]%. Target must be a positive number.
   ```
3. Confirm the project and target coverage increase:
   ```
   Project: [project name]
   Path: [project path]
   Target: Increase coverage by [X]%
   ```

## Step 2: Detect and Bootstrap Test Framework

Scan the project for all testable languages (JavaScript, Ruby, Java). Document what's detected:
```
Detected languages:
  - JavaScript: [yes/no] — [framework: mocha/jest/etc.] — [coverage: nyc/istanbul/etc.]
  - Ruby: [yes/no] — [framework: minitest/rspec] — [coverage: simplecov/etc.]
  - Java: [yes/no] — [framework: junit/testng] — [coverage: jacoco/etc.]
```

If multiple languages are detected, each will be tracked separately in coverage measurement. The target coverage increase applies to the **primary language**, but all languages should be reported.

For framework setup details, refer to the project's own test documentation or README.

After all language frameworks are verified, proceed to Step 3.

## Step 3: Run Current Coverage

### 3.0 Verify Existing Tests Pass
// turbo
Before measuring baseline coverage, verify all existing tests pass. Run `npm test` (and `npm run test:ruby` if Ruby tests exist).

**Guard: Existing tests broken**: If any existing tests fail, stop and inform the user:
```
✗ Existing tests are failing. Fix these before adding new tests:
  [error summary]
```
Do not add new tests on top of a broken test suite.

### 3.1 JavaScript Coverage
// turbo
Run `npm test` in the project directory to get the JS coverage baseline.

1. **Guard: Test runner failure**: If `npm test` fails (non-zero exit code), check:
   - Are dependencies installed? If `node_modules/` is missing, run `npm install` and retry.
   - If tests fail for other reasons, show the error output and stop. Do not proceed with broken tests.

2. **Guard: No coverage output**: If tests pass but no coverage summary is produced, check:
   - Is `nyc` in the test script? If not, update the test script to prefix with `nyc`.
   - Is `.nycrc.json` present? If not, create it with the standard configuration from Step 2.
   - Re-run `npm test` after fixing. If still no output, inform the user and stop.

3. Capture the JS coverage summary (statements, branches, functions, lines).

### 3.2 Ruby Coverage (if applicable)
If Ruby tests were detected in Step 2, run them and capture SimpleCov output:
// turbo
Run `npm run test:ruby` or `ruby src/test/ruby/run_all_tests.rb`.

Capture the Ruby coverage summary (line coverage, branch coverage).

### 3.3 Document Baseline
```
Current Coverage:
  JavaScript (nyc):
    Statements: [X]% | Branches: [X]% | Functions: [X]% | Lines: [X]%
  Ruby (SimpleCov):        [if applicable]
    Lines: [X]% | Branches: [X]%
```
5. **Validate the target**: If the current line coverage + requested increase exceeds 100%, cap the target at 100% and inform the user:
   ```
   ⚠ Requested +[X]% would exceed 100%. Adjusting target to 100% (current [Y]%, max possible gain: +[100-Y]%).
   ```
   If coverage is already at or above 100%, inform the user and stop:
   ```
   ✓ Coverage is already at [X]%. No further increase possible.
   ```

## Step 4: Identify Uncovered Files

1. Parse the coverage report to find files with the lowest coverage.
2. Rank files by **release confidence impact** — prioritize files that, if broken, would cause a production incident. Use this weighted criteria:
   - **Data mutation risk (highest weight)**: Files that insert, update, or delete records (database DML). A bug here causes data corruption.
   - **Integration points**: Files that call external APIs or cross-service operations. A bug here causes cascading failures.
   - **Business logic complexity**: Files with conditional branching, calculations, or state transitions. A bug here causes incorrect behavior.
   - **User-facing impact**: Files behind forms, UI actions, or client scripts. A bug here is immediately visible to users.
   - **Change frequency**: Files modified recently or frequently (check `git log --oneline -5 [file]`). Actively changing code is more likely to regress.
   - **Uncovered lines (lowest weight)**: Raw coverage gap. Only use as a tiebreaker — a 50-line utility with DML matters more than a 500-line config loader.
3. Present a prioritized list:
   ```
   Priority | File                        | Current | Uncovered Lines | Potential Gain
   ---------|-----------------------------|---------|-----------------|--------------
   1        | [file path]                 | [X]%    | [N] lines       | ~[Y]% gain
   2        | [file path]                 | [X]%    | [N] lines       | ~[Y]% gain
   ...
   ```
4. **Filter out orchestrator files**: Before finalizing the priority list, identify and deprioritize pure orchestrator files — files whose only method is `initialize` (or a single entry point) that just instantiates other classes and calls their methods sequentially with try/catch wrappers. These files have no testable logic of their own. Mark them as:
   ```
   [file path] — SKIP (pure orchestrator, no testable logic)
   ```
   Do not generate tests for orchestrator files. Focus effort on files with actual business logic, data transformation, or DML operations.

5. **Guard: No testable files**: If all uncovered files are non-testable (XML, JSON, config), or if the coverage report shows no files below 100%, inform the user:
   ```
   ✗ No testable files with coverage gaps found.
     Possible causes:
     - All files are already at 100% coverage
     - Uncovered files are not included in the coverage report (check nyc/SimpleCov include/exclude config)
     - Remaining gaps are in non-testable files (XML, config)
   ```
   If files exist but aren't in the report, suggest updating the coverage configuration to include them.

   **Multi-language note**: When ranking files, include both JS and Ruby files in the same priority list. A high-risk Ruby file with no tests may be more impactful than a low-risk JS file.

5. Ask the user to confirm which files to target, or proceed with the top-ranked files.

## Step 4b: Pre-Test Static Analysis

Before writing tests, scan the prioritized source files using the **Pre-Test Static Analysis Rules** in `rules/unit-test.md`. Fix any issues in the source XML **before** writing tests.

Document fixes:
```
Pre-test fixes applied:
  - [file]: [description of fix]
```

## Step 5: Generate Tests (Per File)

For each target file, in priority order:

### 5.1 Run /create-unit-test for the Module
Execute the `/create-unit-test` workflow for the target module. This handles the full per-file process:
- Module analysis and existing test detection (Steps 3-4)
- Implementation issue identification (Step 4)
- Test file creation with appropriate mocking (Steps 5-6)
- Test case writing with happy path, edge cases, and error conditions (Step 7)
- Mock audit (Step 8)
- Test execution (Step 9)
- Quality gate (Step 10)
- Release confidence gate (Step 11)
- Refinement and implementation issue summary (Step 12)

### 5.1b Fix Source Bugs Discovered During Testing
If test failures reveal source code bugs (not test bugs), follow the **Source Bug Fix Patterns** in `rules/unit-test.md`. Fix the source **before** adjusting the test. After fixing source XML, re-extract JS (`npm run extract`) and re-run tests before continuing.

### 5.2 Measure Progress
// turbo
Run `npm test` (and `npm run test:ruby` if Ruby files were tested) to capture updated coverage.

```
File: [file path] ([language])
  Before: [X]% → After: [Y]% (+[Z]%)
  
Running Total:
  JS Lines: [X]% → [Y]% (target: [T]%)
  Ruby Lines: [X]% → [Y]%              [if applicable]
  Progress: [current gain] / [target gain]
```

If the target has been reached, proceed to Step 5.3.
If not, proceed to the next file in the priority list.

### 5.3 Refactor Generated Tests
After all test files are written and the target is reached, apply the **Test Refactoring Rules** in `rules/unit-test.md`.

**Important for multi-session work**: If tests are being written across multiple sessions, run this refactoring check at the end of **each session**, not just at the very end. Duplicate `describe` blocks and weak assertions accumulate across sessions and are harder to clean up later.

// turbo
Run tests after refactoring to verify no regressions.

### 5.4 Build System Verification
If the project uses an outer build system (Maven, Gradle), run the full build to verify integration:

// turbo
```bash
mvn clean install    # for Maven projects
```

Verify:
- Both JS and Ruby tests pass within the Maven lifecycle
- SDLC annotation warnings are acceptable (not errors)
- Assembly/packaging succeeds
- No new test failures introduced

If the build fails, fix the issue before proceeding to Step 6.

### 5.5 Commit and Create PR
1. Create a feature branch (e.g., `scratch/update-unit-test-coverage`)
2. Stage all changed files: `git add -A src/test/js/ src/main/` (include source XML fixes)
3. Commit with a descriptive message:
   ```
   MAINT: updating unit tests coverage
   
   - [summary of changes]
   - Coverage: [before]% → [after]%
   ```
4. Push the branch and create a PR targeting the branch specified by the user (default: `master`)
5. Include the coverage summary table and test list in the PR body

> **Reminder**: After completing the summary (Step 6), you MUST proceed to Step 7 (Workflow Evaluation). Do not end the conversation without it.

## Step 6: Summary

After all files are processed or the target is reached, provide a summary:

```
## Coverage Increase Summary

JavaScript (nyc):
  Baseline:  Statements: [X]% | Branches: [X]% | Functions: [X]% | Lines: [X]%
  Final:     Statements: [Y]% | Branches: [Y]% | Functions: [Y]% | Lines: [Y]%
  Delta:     Statements: +[Z]% | Branches: +[Z]% | Functions: +[Z]% | Lines: +[Z]%

Ruby (SimpleCov):                    [if applicable]
  Baseline:  Lines: [X]% | Branches: [X]%
  Final:     Lines: [Y]% | Branches: [Y]%
  Delta:     Lines: +[Z]% | Branches: +[Z]%

Files tested: [N] ([N] JS, [N] Ruby)
Tests added: [N] ([N] JS, [N] Ruby)
Implementation issues found: [N]
```

### Tests Added
| File | Tests Added | Coverage Gain | Risk Level |
|------|-------------|---------------|------------|
| [file] | [N] | +[X]% | High/Medium/Low |

### Implementation Issues Found
List all issues identified during testing, prioritized by severity:
| Priority | File | Issue | Suggested Fix |
|----------|------|-------|---------------|
| 1 | [file] | [issue] | [fix] |

### Release Confidence Assessment
Rate the overall release confidence improvement:
```
Before: [Low/Medium/High] — [reason, e.g., "core DML logic untested"]
After:  [Low/Medium/High] — [reason, e.g., "all DML paths tested with data integrity assertions"]
```

Highlight the most impactful tests added — the ones that would catch a real production bug:
| Test | What it protects against |
|------|-------------------------|
| [test name] | [e.g., "Catches if incident state is set to wrong value during escalation"] |

### Istanbul Instrumentation Gaps
If branches show as uncovered but tests clearly execute them, document them per the **Istanbul Instrumentation Gaps** section in `context/js-unit-test-context.md`. These are tooling limitations, not test gaps.

### Remaining Gaps
If the target was not fully reached:
- Files that still need coverage, ranked by release risk
- Estimated effort to close the remaining gap
- Recommended next steps

## Step 7: Workflow Evaluation

> **MANDATORY**: This step must be completed before ending the conversation. Do NOT skip it. If the user ends the conversation before this step, remind them that workflow evaluation is required.

// turbo
Evaluate how this workflow performed during this session and propose improvements.

1. **Rate the workflow execution** (1-5) on:
   - **Clarity**: Were the steps clear and unambiguous?
   - **Completeness**: Were any steps missing or unnecessary?
   - **Efficiency**: Were there steps that caused wasted effort or backtracking?
   - **Quality of output**: Did the workflow produce high-quality, release-confidence-building tests?

2. **Document friction points** — any step where:
   - The instructions were unclear or ambiguous
   - A step was skipped because it didn't apply
   - A step was missing that would have helped
   - The order of steps should be changed
   - A guard or check would have caught an issue earlier
   - The `/create-unit-test` delegation didn't work smoothly

3. **Propose specific improvements** — for each friction point, write a concrete edit:
   ```
   ### Improvement: [Brief Description]
   **Step affected**: [Step number]
   **Problem**: [What went wrong or was unclear]
   **Proposed change**: [Exact wording or structural change]
   ```

4. **If improvements are identified**, create a branch and PR to update this workflow:
   - Branch: `scratch/improve-increase-coverage-workflow`
   - Edit the relevant files in the `windsurf-helper` repo (`workflow/increase-coverage.md`)
   - PR title: `Improve /increase-coverage workflow based on [project name] session`
   - PR body: Include the evaluation ratings, friction points, and specific changes made

5. If no improvements are needed, state: "Workflow executed cleanly — no changes proposed."

// turbo
```bash
bash .windsurf/hooks/log-workflow.sh workflow_complete increase-coverage
```

## Notes

- This workflow applies the `unit-test` rules automatically, including Test Quality Rules, Pre-Test Static Analysis Rules, Source Bug Fix Patterns, Test Refactoring Rules, and Code Issue Identification Rules.
- Quality over quantity: it is better to have fewer tests with meaningful assertions than many tests that just execute code.
- Release confidence over coverage percentage: a project at 60% coverage with all DML and integration paths tested is safer to release than a project at 90% coverage where only getters and formatters are tested.
- If a module is fundamentally untestable without major refactoring, flag it and move to the next file rather than writing brittle workaround tests.
- For large projects, this workflow may need to be run across multiple sessions. Track progress in the coverage summary.
- **Multi-language projects**: JS and Ruby coverage are tracked separately because they use different tools (nyc vs SimpleCov). The target coverage increase applies to the primary language. Report both in the summary.
- **Test framework setup**: Refer to the project's own test documentation for bootstrap recipes and framework-specific limitations.
