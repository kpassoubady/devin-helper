---
name: pr-resolve-comments
description: Analyze PR review comments and suggest code changes to address them (read-only, no changes made)
---

# PR Review Comments Resolution Workflow

This workflow analyzes existing review comments on a GitHub Pull Request and suggests code changes to address them. **It does NOT make any changes, comments, or modifications to the PR or repository.**

## Prerequisites
- GitHub MCP server must be configured
- Valid PR URL with existing review comments
- URL format: `https://github.com/{owner}/{repo}/pull/{number}`

## Output Location
Analysis files are saved to:
```
pr-comments/
  PR-{number}/
    RESOLUTION_ANALYSIS.md    # Detailed analysis with suggested fixes
    SUMMARY.md                # Quick summary of comments and status
```

## Workflow Steps

### Step 1: Parse PR URL
Extract owner, repo, and PR number from the provided URL.

```
Example URL: https://github.com/my-org/my-repo/pull/421
- Owner: my-org
- Repo: my-repo
- PR Number: 421
```

### Step 2: Create Output Directory
Create the output folder for this PR analysis:
```
mkdir -p pr-comments/PR-{number}
```

### Step 3: Fetch PR Details
Use GitHub MCP to get PR information:

```
Tool: mcp0_pull_request_read
Parameters:
  - method: "get"
  - owner: <extracted_owner>
  - repo: <extracted_repo>
  - pullNumber: <extracted_number>
```

### Step 4: Get Review Comments
Fetch all review comments (threaded discussions on code):

```
Tool: mcp0_pull_request_read
Parameters:
  - method: "get_review_comments"
  - owner: <extracted_owner>
  - repo: <extracted_repo>
  - pullNumber: <extracted_number>
```

### Step 5: Get PR Reviews
Fetch all reviews submitted on the PR:

```
Tool: mcp0_pull_request_read
Parameters:
  - method: "get_reviews"
  - owner: <extracted_owner>
  - repo: <extracted_repo>
  - pullNumber: <extracted_number>
```

### Step 6: Get Changed Files
Fetch the files changed in PR to understand context:

```
Tool: mcp0_pull_request_read
Parameters:
  - method: "get_files"
  - owner: <extracted_owner>
  - repo: <extracted_repo>
  - pullNumber: <extracted_number>
```

### Step 7: Fetch FULL File Contents (CRITICAL FOR CONTEXT)
**IMPORTANT**: Do NOT rely only on the diff or comment snippets. For each file with review comments, fetch the COMPLETE file content to understand the full context.

For each file with review comments:
```
Tool: mcp0_get_file_contents
Parameters:
  - owner: <owner>
  - repo: <repo>
  - path: <file_path>
  - ref: <head_branch>  # Current version with PR changes
```

Also fetch the base version:
```
Tool: mcp0_get_file_contents
Parameters:
  - owner: <owner>
  - repo: <repo>
  - path: <file_path>
  - ref: <base_branch>  # Original version before PR
```

This provides:
- Complete understanding of the file structure
- Context around the lines where comments were made
- Related functions/classes that may need changes
- Import statements and dependencies
- Existing patterns to follow when making fixes

### Step 8: Search for Related Code Patterns
Use GitHub code search to find similar patterns in the codebase:

```
Tool: mcp0_search_code
Parameters:
  - query: "<function_name> OR <pattern> repo:{owner}/{repo}"
```

This helps:
- Understand how similar issues were solved elsewhere
- Maintain consistency with codebase conventions
- Find examples to base suggestions on

### Step 9: Analyze Each Review Comment With Full Context
For each unresolved review comment:
1. Read the FULL file content, not just the diff snippet
2. Understand what the reviewer is asking
3. Identify the specific code section and its surrounding context
4. Look at related code patterns in the repository
5. Determine what changes would address the feedback
6. Generate suggested code modifications that fit the codebase style

### Step 10: Generate Resolution Report
Create a markdown report with suggested changes:

```markdown
# PR Review Comments Resolution Analysis

## PR Information
| Field | Value |
|-------|-------|
| PR Number | #XXX |
| Title | ... |
| Total Review Comments | X |
| Unresolved Threads | Y |

## Review Comments Summary

| # | File | Reviewer | Status | Summary |
|---|------|----------|--------|---------|
| 1 | path/file.ext | @user | Unresolved | Brief description |
| 2 | path/file2.ext | @user2 | Resolved | Brief description |

---

## Detailed Analysis & Suggested Changes

### Comment #1
**File**: `path/to/file.ext`
**Line**: 42
**Reviewer**: @username
**Comment**:
> Original review comment text here

**Analysis**:
Understanding of what the reviewer wants.

**Suggested Change**:
```language
// Current code (lines X-Y):
existing code here

// Suggested replacement:
new code here
```

**Explanation**:
Why this change addresses the feedback.

---

### Comment #2
...

---

## Summary of All Suggested Changes

### File: `path/to/file1.ext`
- Line 42: Change X to Y
- Line 78: Add error handling

### File: `path/to/file2.ext`
- Line 15: Update variable name
- Line 30-35: Refactor loop

## Implementation Checklist
- [ ] Change 1 in file1.ext
- [ ] Change 2 in file1.ext
- [ ] Change 3 in file2.ext

## Notes
Additional context or caveats about the suggested changes.
```

### Step 11: Save Analysis Files
Save the analysis to local files:

**File 1: `pr-comments/PR-{number}/RESOLUTION_ANALYSIS.md`**
Contains the full detailed analysis with all suggested fixes.

**File 2: `pr-comments/PR-{number}/SUMMARY.md`**
Contains a quick summary:
```markdown
# PR Comments Resolution Summary

## Quick Info
| Field | Value |
|-------|-------|
| PR | #{owner}/{repo}#XXX |
| Total Comments | X |
| Unresolved | Y |
| Suggestions Provided | Z |

## Comments Overview
| # | File | Reviewer | Status | Has Fix |
|---|------|----------|--------|---------|
| 1 | file.ext | @user | Unresolved | ✅ |
| 2 | file2.ext | @user2 | Resolved | - |

## Quick Fixes Summary
1. `file.ext:42` - Add error handling
2. `file.ext:78` - Rename variable
3. `file2.ext:15` - Fix typo

## Links
- PR URL: https://...
- Analysis Date: YYYY-MM-DD
```

### Step 12: Display Output
Display the analysis in chat AND confirm files were saved.

## IMPORTANT CONSTRAINTS

⚠️ **READ-ONLY WORKFLOW** ⚠️

This workflow MUST NOT:
- Add any comments to the PR
- Reply to any review comments
- Submit any review
- Resolve any comment threads
- Modify any files in the repository
- Push any commits
- Create any branches

This workflow ONLY:
- Reads PR information and review comments via GitHub MCP
- Fetches FULL file contents for complete context
- Searches for related code patterns in the repository
- Analyzes what reviewers are requesting
- Suggests code changes in chat/console output
- Saves analysis files locally (pr-comments/ folder)
- Provides copy-pasteable code snippets for manual implementation

## Handling Different Comment Types

### Code Quality Comments
- Analyze the specific code concern
- Fetch full file to understand structure
- Suggest refactored code with explanation

### Bug/Logic Comments
- Understand the reported issue
- Review related code in repository
- Provide corrected code logic

### Style/Convention Comments
- Identify the style requirement
- Search for similar patterns in codebase
- Show properly formatted code matching project style

### Documentation Comments
- Determine what documentation is needed
- Look at existing docs in repo for format
- Provide suggested doc strings/comments

### Security Comments
- Analyze the security concern
- Search for security patterns used elsewhere
- Suggest secure implementation

## Example Usage

User: `/pr-resolve-comments https://github.com/my-org/my-repo/pull/421`

Output: 
1. Analysis report displayed in chat with suggested fixes
2. Files saved to `pr-comments/PR-421/RESOLUTION_ANALYSIS.md` and `pr-comments/PR-421/SUMMARY.md`

## Tips for Best Results

1. **Provide context**: If you know the codebase well, mention relevant patterns
2. **Specify priority**: Ask to focus on critical/blocking comments first
3. **Request format**: Ask for changes in specific format (patch, full file, etc.)
