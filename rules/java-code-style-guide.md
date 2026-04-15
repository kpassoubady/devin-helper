---
trigger: glob
globs: ["**/*.java"]
---

# Java Coding Guidelines

## Naming Conventions

- **Packages:** Lowercase, dot-separated. No underscores or camelCase.
- **Classes/Interfaces:** UpperCamelCase.
- **Methods/Variables:** lowerCamelCase.
- **Constants:** ALL_CAPS with underscores.
- **Fields:** Instance fields prefixed with `f`, static fields must be thread-safe or immutable. Do not use the `this` keyword for field access unless necessary to disambiguate.

## Structure

- **Single-responsibility classes.** Prefer under 200 lines (excluding comments/whitespace).
- **Limit scope:** Use the narrowest possible visibility for classes, fields, and methods.
- **Avoid unnecessary getters/setters and naked field access.**
- **Use final for constants and immutable patterns.**
- **DTO should preferably have final instance variables.**
- **Add @Inject to constructors where we expect Guice injection and add that class to ProminGuiceModule.java.**
- **Import statements:**
    - Use fully qualified names for static imports.
    - Use wildcard imports only when necessary (e.g., for large libraries).

## Generics

- **Prefer lists over arrays.**
- **Prefer enhanced for-loops over iterators.**

## Logic

- **Validate early, return early.** Avoid deep nesting.
- **Use switch for strings when applicable.**
- **Use Map's compute/merge/replace methods where possible.**
- **Use ClientException when possible to communicate the validation issues to user.**
- **Try to use NamedMessage.getMessage("Text1") when passing user facing messages.**

## Documentation

- **Code and comments must stay in sync.**
- **Use clear, third-person narrative in comments.**
- **Use inline comments sparingly but helpfully.**
- **Favor self-documenting code over excessive comments.**
- **Use Javadoc on public APIs only where it adds value.**
- **Don't use empty Javadoc tags.**
- **Use `@Override` for clarity and compiler checking.**

## Testing

- **Use JUnit for unit tests.**
- **Use Mockito for mock objects.**
- **Use JUnit assertions.**
- **Write tests for all public methods.**
- **Unit tests should be in the same package as the class under src/test directory.**