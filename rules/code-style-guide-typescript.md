---
trigger: glob
globs: ["**/*.ts", "**/*.tsx"]
---

## File Types and Language
- **ALWAYS create new files as TypeScript (.ts) files**, not JavaScript (.js)
- Only use JavaScript (.js) when modifying existing JavaScript files that cannot be converted
- When working with JavaScript files, use JSDoc for typing

## Formatting
- Use tabs for indentation, not spaces.
- Ensure there are no trailing spaces (or tabs) at the end of lines.
- Never use nested templated string literals.

## Naming Conventions
- Prefer descriptive variable and function names (e.g., `calculateInvoiceTotal` not `calc`)
- Use camelCase for variables and functions
- Use PascalCase for types, interfaces, and classes
- Use UPPER_SNAKE_CASE for constants

## TypeScript Specifics
- Prefer using TypeScript `type` over `interface` for object definitions
- Always include explicit return types for functions
- Use TypeScript's built-in types when possible (e.g., `Record<string, any>` instead of `{[key: string]: any}`)
- Avoid `any` type when possible; use more specific types

## Functions
- Keep all functions under 40 lines. If longer, break them into smaller reusable functions with clear naming
- Ensure functions have maximum 3 levels of IF or FOR statements
- Use `async/await` over `.then()` promises

## Documentation
- All new functions and TypeScript types must include meaningful TSDoc (simplified version, without types)
- Comments should describe purpose and usage, not just restate the code
- Avoid generic phrases like "This function does something"
- For members of types or interfaces, use single line comment blocks: `/** Name of the event being tracked */`

## Imports/Exports
- Never add new dependencies automatically. Always ask for confirmation.
- Group imports by source (internal vs external)
- Use named exports instead of default exports
- Keep import statements organized and alphabetized within their groups

## Error Handling
- Provide meaningful error messages
- For utility functions, errors should be thrown

## Examples

### Good TypeScript Example:

```typescript
/**
 * Calculates the total price including tax
 *
 * @param basePrice - Base price of the item
 * @param taxRate - Tax rate as a decimal (e.g., 0.07 for 7%)
 * @returns Total price with tax
 */
export function calculateTotalPrice(basePrice: number, taxRate: number): number {
	if (basePrice < 0) {
		throw new Error('Base price cannot be negative');
	}

	const taxAmount = basePrice * taxRate;
	return basePrice + taxAmount;
}
```

### Good Type Definition Example:

```typescript
/**
 * Configuration options for the telemetry service
 */
type TelemetryConfig = {
	/** API endpoint for sending telemetry data */
	endpoint: string;

	/** Whether to enable debug logging */
	debug?: boolean;

	/** Maximum number of events to batch */
	batchSize?: number;
};
```

### Good JavaScript with JSDoc Example:

```javascript
/**
 * Formats a date string into a localized format
 *
 * @param {string} dateString - ISO date string to format
 * @param {string} [locale='en-US'] - Locale to use for formatting
 * @returns {string} Formatted date string
 */
export function formatDate(dateString, locale = 'en-US') {
	const date = new Date(dateString);
	return new Intl.DateTimeFormat(locale).format(date);
}
```
