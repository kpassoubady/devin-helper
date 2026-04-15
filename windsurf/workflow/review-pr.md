---
description: Conduct a detailed code review for a pull request
---

# Pull Request Review Workflow

## 0. Log Workflow Start

// turbo
```bash
bash .windsurf/hooks/log-workflow.sh workflow_start review-pr
```

## 1. Setup and PR Retrieval

1. Obtain the PR ID and repository name from the user
   ```
   PR ID: [Number]
   Repository: [Name]
   ```

// turbo
2. Fetch the PR details using GitHub API
   ```
   gh pr view [PR_ID] --repo dev/[REPO_NAME] --json title,number,author,body,files,commits,additions,deletions,changedFiles
   ```

3. Clone the repository if not already available
   ```
   git clone https://github.com/dev/[REPO_NAME].git
   ```

// turbo
4. Check out the PR branch
   ```
   gh pr checkout [PR_ID]
   ```

If the user provides a list of file paths instead of a PR, use that list for the review.
If no PR is provided, get all staged files using:
```
git diff --name-only --staged
```

## 2. PR Overview Analysis

1. Extract and document key PR metadata
   ```
   Title: [PR Title]
   Author: [Author Name]
   Description: [PR Description]
   Files Changed: [Number]
   Additions: [Number]
   Deletions: [Number]
   ```

2. Identify the purpose of the PR (select all that apply):
   - [ ] Bug fix
   - [ ] New feature
   - [ ] Enhancement to existing feature
   - [ ] Refactoring
   - [ ] Performance improvement
   - [ ] Documentation update
   - [ ] Test addition/modification
   - [ ] Configuration change

3. Review linked issues or tickets
   - Note issue IDs: [List of IDs]
   - Verify the PR addresses all requirements in linked issues

## 3. Code Change Review

For all identified files, deeply analyze the code diffs.

Consider how the changes integrate with existing code and impact the overall platform.
Critically, infer the code's underlying intent and evaluate the solution against that intended purpose. Does it achieve its goal effectively and elegantly?

### 3.1 Rule-Based Analysis

For each file, perform a rule-based analysis:

1. **Identify File Type**: Determine the specific type of file (e.g., script include, business rule, client script, Java, XML).
2. **Apply Specific Rules** per `rules/file-type-review-mapping.md` based on file type.

### 3.2 Test File Review

- [ ] Tests exist for all new/modified functionality
- [ ] All branches and edge cases covered
- [ ] Tests are idempotent (can run multiple times)
- [ ] Proper assertions with meaningful messages
- [ ] Test data properly cleaned up

## 4. Issue Documentation

For each issue found, document using this format:

```
### Issue [Number]: [Brief Description]

**Location**: [File path and line numbers]
**Severity**: [Critical/Major/Minor/Nitpick]
**Category**: [Functionality/Architecture/Coding Standards/Performance/Security/Testing/Documentation]

**Description**:
[Detailed description of the issue]

**Why it's a concern**:
[Explanation of why this is problematic]

**Suggested solution**:
[Specific recommendation for fixing the issue]
```

## 5. Positive Aspects Documentation

```
### Positive Aspect [Number]: [Brief Description]

**Location**: [File path or general area]
**Category**: [Code Quality/Performance/Architecture/Testing/Documentation]

**Description**:
[Detailed description of what was done well]
```

## 6. Final Recommendation

Based on the review, provide one of the following recommendations:

- **Approve**: Code meets all standards and is ready to merge
  - No critical or major issues found
  - Minor issues, if any, are documented but don't block merging

- **Approve with Minor Comments**: Code is generally good but has minor issues
  - No critical issues found
  - Minor issues should be addressed in this PR or tracked for follow-up

- **Request Changes**: Code has significant issues that need addressing
  - Critical or major issues found that must be fixed before merging
  - Specific changes required are clearly documented

## 7. Summary

Create a summary that includes:

- Total number of files reviewed
- Number of findings categorized by severity (Critical, Major, Minor, Nitpick)
- A clear list of items that still require the PR author's attention
- Follow-up actions (re-review, tickets for deferred issues, etc.)

> **Reminder**: You MUST proceed to Step 8 (Workflow Evaluation) after completing the summary. Do not end the conversation without it.

## 8. Workflow Evaluation

> **MANDATORY**: This step must be completed before ending the conversation. Do NOT skip it. If the user ends the conversation before this step, remind them that workflow evaluation is required.

// turbo
Evaluate how this workflow performed during this session and propose improvements.

1. **Rate the workflow execution** (1-5) on:
   - **Clarity**: Were the steps clear and unambiguous?
   - **Completeness**: Were any steps missing or unnecessary?
   - **Efficiency**: Were there steps that caused wasted effort or backtracking?
   - **Quality of output**: Did the workflow produce a thorough, actionable review?

2. **Document friction points** — any step where:
   - The instructions were unclear or ambiguous
   - A step was skipped because it didn't apply
   - A step was missing that would have helped
   - The order of steps should be changed
   - A rule file was missing coverage for a file type encountered
   - The findings format didn't capture an issue well

3. **Propose specific improvements** — for each friction point, write a concrete edit:
   ```
   ### Improvement: [Brief Description]
   **Step affected**: [Step number]
   **Problem**: [What went wrong or was unclear]
   **Proposed change**: [Exact wording or structural change]
   ```

4. **If improvements are identified**, create a branch and PR to update this workflow:
   - Branch: `scratch/improve-review-pr-workflow`
   - Edit the relevant files in the `windsurf-helper` repo (`workflow/review-pr.md`, and any rules files if gaps were discovered)
   - PR title: `Improve /review-pr workflow based on [PR number] session`
   - PR body: Include the evaluation ratings, friction points, and specific changes made

5. If no improvements are needed, state: "Workflow executed cleanly — no changes proposed."

// turbo
```bash
bash .windsurf/hooks/log-workflow.sh workflow_complete review-pr
```