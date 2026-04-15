# Root Cause Verification Techniques

Techniques for empirically verifying root causes when debugging code. Use these when you cannot run the code locally.

## Server-Side Code

For code that cannot be executed locally, verify the root cause by **static analysis**:

1. Trace every caller of the buggy function.
2. Read the full execution chain — follow the call chain upstream to understand who sets the relevant state (system properties, config values, environment variables) and under what conditions.
3. Confirm the logical flaw by reasoning through the code with **concrete example inputs** matching the defect's steps to reproduce.
4. Check for **multiple layers of defense**: if a value is set in one place and consumed in another, verify the entire chain — the bug may be in the setter, the consumer, or the infrastructure that connects them.
5. Write unit tests that prove the fix: test fails without fix, passes with fix.

## UI Client Scripts and Component Configurations

For code that cannot be unit-tested directly, verify by **static analysis of the full event-to-state chain**:

1. **Event trigger**: Which event triggers the handler?
2. **State reads/writes**: What state variables does the handler read and write?
3. **UI bindings**: Which UI component properties are bound to those state variables?
4. **Code path completeness**: Do all code paths correctly update the bound state?

Check for:
- Missing state resets
- Stale bindings
- Code paths that skip cleanup (e.g., early `return` statements that bypass `setState` calls)

## General Verification Checklist

Regardless of code type, always:

1. **Prove the causal chain**: Demonstrate with concrete output (command results, log lines, variable values) that the identified root cause directly produces the observed symptom.
2. **Verify the fix location**: Confirm the code you plan to change is actually executed in the failing scenario. Check for:
   - Other code paths that may set the same value earlier
   - Caching layers that may bypass your code
   - External configuration that may override your code
3. **Test the negative case**: Verify that without your fix, the bug reproduces. Then verify that with your fix, it doesn't.
4. **Check scope**: If the defect is version-specific, verify why it doesn't affect other versions. If you can't explain the specificity, your analysis may be incomplete.
5. **Identify the introducing commit**: Use `git log -S` and `git blame` to find the exact commit that introduced the bug. Document the commit hash, message, author, date, and associated story/defect number.
