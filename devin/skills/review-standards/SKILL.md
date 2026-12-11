---
name: review-standards
description: Review checklists for plans, code, and tests. Use when performing reviews to ensure consistent quality checks.
---

# Review Standards

Checklists for consistent quality reviews across plans, code, and tests.

---

## Plan Review Checklist

Use after planner completes. Focus: Architecture, approach validation, completeness.

### Completeness
- [ ] All acceptance criteria have corresponding plan steps
- [ ] Approach is clearly stated (not "Option A or B")
- [ ] Root cause analysis is valid (for bug fixes)
- [ ] Steps are in correct dependency order

### Clarity
- [ ] Interface signatures are provided
- [ ] No obvious architectural issues
- [ ] Performance/memory considerations addressed
- [ ] Edge cases considered

### System Thinking
- [ ] Cross-project impacts identified
- [ ] Upstream/downstream dependencies noted
- [ ] Backward compatibility assessed

---

## Code Review Checklist

Use after implementor completes. Focus: Security, performance, maintainability.

### Priority Framework

| Priority | Focus |
|----------|-------|
| **Critical** | Security, data loss, resource leaks, breaking changes, thread safety |
| **High** | Error handling, performance, validation, business logic |
| **Medium** | Clarity, naming, duplication, test quality |
| **Low** | Style, simplification, documentation |

### Implementation Alignment
- [ ] Implementation matches the plan (no undisclosed deviations)
- [ ] Implementation matches stated approach (say/do alignment)
- [ ] All acceptance criteria are met

### Security
- [ ] No security vulnerabilities
- [ ] Input validation present
- [ ] No hardcoded credentials

### Quality
- [ ] Error handling is complete
- [ ] Performance is acceptable
- [ ] Code is readable and maintainable

---

## Test Review Checklist

Use when reviewing tests. Focus: Coverage, independence, brittleness.

### Coverage
- [ ] Tests cover acceptance criteria
- [ ] Happy path tested
- [ ] Edge cases covered (null, empty, boundary)
- [ ] Error handling tested

### Quality
- [ ] Tests are independent and deterministic
- [ ] No implementation-detail testing (brittle tests)
- [ ] Coverage target met
- [ ] Arrange-Act-Assert structure followed

### Naming
- [ ] Test names describe expected behavior
- [ ] Clear what's being tested and why
