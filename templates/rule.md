---
trigger: glob
globs: ["*.js", "*.ts"]
---
<!-- Replace globs above with the file types this rule applies to -->
<!-- Rule files must be under 10 KB. Split into -1.md / -2.md if larger. -->
<!-- Only rules/file-type-review-mapping.md may use trigger: always_on -->

# Rule Title

Brief description of what this rule covers and which file types it applies to.

---

## Rule 1: [Name]

**What**: Describe the required or prohibited behavior in one sentence.

**Why**: Explain the impact of violating this rule — performance, security, data integrity, maintainability.

**Example (violation)**:

```javascript
// Bad: explanation of why this is wrong
const items = getItems();
for (const item of items) {
    const detail = await fetchDetail(item.id); // Database/API call inside a loop
    process(detail);
}
```

**Example (correct)**:

```javascript
// Good: batch the queries outside the loop
const items = getItems();
const ids = items.map(item => item.id);
const details = await fetchDetailsBatch(ids);
for (const detail of details) {
    process(detail);
}
```

---

## Rule 2: [Name]

**What**: ...

**Why**: ...

**Example (violation)**:

```javascript
// Bad:
```

**Example (correct)**:

```javascript
// Good:
```
