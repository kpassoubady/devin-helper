# Model Selection Strategy

Use the most efficient model that can handle the job.

## General Guidance

| Task Type | Model Tier | Examples |
|-----------|------------|----------|
| Simple | Fastest/cheapest | Reading, searching, status checks, data extraction |
| Standard | Mid-tier | Writing code, reviewing, debugging, reasoning |
| Complex | Most capable | Architecture, security audits, critical decisions |

## Decision Tree

```
Read/search/check only? → Fast model
Writing code or deep analysis? → Standard model
Critical decision or previous attempt failed? → Capable model
```

**Default:** Use the fastest model that works. Only upgrade when capability gap is real.
