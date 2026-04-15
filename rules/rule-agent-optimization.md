# Rule Optimization

**Keep rules concise to minimize AI context window usage.**

## Optimization Targets

| Content Type | Target | Optimize If Exceeds |
|--------------|--------|---------------------|
| Glob-triggered rules | 40-70 lines | 70 lines |
| General instruction | 40-60 lines | 60 lines |

## When to Optimize

- New rule created in `rules/`
- Existing rule significantly expanded (50+ lines added)
- User asks to "optimize this rule" or "make this more concise"

## How to Optimize

**Keep:** core triggers, 1-2 essential examples, decision logic
**Remove:** examples beyond 2, "Benefits" sections, redundant explanations, duplicate content

## When NOT to Optimize

- File is already at or below target, or experimental/draft
