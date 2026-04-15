---
trigger: glob
globs: ["**/*.js", "**/*.ts", "**/*.java", "**/*.rb", "**/*.go"]
---

# Defect Fix Discipline

Before proposing any fix, always:

## 1. Read the file first
Never suggest a fix based on a description alone. Read the actual source. Look for prior partial fix attempts — comments referencing issue/ticket numbers are strong signals that someone already tried something.

## 2. Match the symptom to the root cause
- **Consistent failure** → wrong listener target, missing listener, wrong condition
- **Intermittent failure** → context-dependent code path (e.g., mouse in iframe vs parent doc, race condition, multiple iframes)

"Intermittent" almost always means the fix needs to handle multiple code paths, not just one.

## 3. Trace the full event/data flow end-to-end
For mouse/drag bugs: where is the pointer when the event fires? In-parent vs in-iframe are completely different paths. `mouseup` inside an iframe does NOT bubble to the parent window.

## 4. Treat prior partial fixes as diagnostic clues
If a previous fix comment says "window.mouseup was missed", ask *why* it was missed — don't just add another listener on top.

## 5. Propose one correct fix, not layered workarounds
Each additional fallback listener added without understanding the root cause is technical debt. Understand the failure scenario first, then fix the exact broken path.
