---
trigger: glob
globs: ["*.ts", "*.tsx", "*.js", "*.jsx", "*.html", "*.css", "*.scss", "*.xml"]
---

## Accessibility Best Practices

Apply these rules when reviewing any UI code (web components, SPA frameworks, server-rendered HTML).

### Scope

- UI-rendering code and templates (TS/TSX/JS/JSX/HTML)
- Styles that affect readability and focus visibility (CSS/SCSS)

### Severity Guidance

- **Critical**: Blocks keyboard users or AT users from completing primary actions; incorrect/invalid ARIA roles/required attributes; non-semantic interactive elements without accessible semantics.
- **Major**: Missing accessible names/labels, broken focus management for modals/drawers, missing announcements for important dynamic updates.
- **Minor**: Redundant/noisy ARIA, decorative media not hidden from AT, non-token colors, focus outline removed without replacement.

### Confidence Guidance

- **High**: Violation is directly visible in the diff (missing label/role/tabIndex/keyboard activation/focus management).
- **Medium**: Likely issue but depends on surrounding code or runtime behavior.

### ARIA Roles and Attributes

- **Critical**
	- Non-semantic interactive elements must have appropriate semantics and accessibility support:
		- If using `<div>`/`<span>` as a control, ensure appropriate `role`, keyboard activation, and focusability (`tabIndex="0"`).
	- `role` must be valid and appropriate.
	- Required ARIA attributes must be present for composite roles (examples):
		- `role="combobox"` with `aria-expanded`
		- `role="slider"` with `aria-valuenow`/`aria-valuemin`/`aria-valuemax`
		- `role="checkbox"` with `aria-checked`

- **Major**
	- Interactive elements must have an accessible name:
		- Provide visible text, or `aria-label`, or `aria-labelledby`.
	- Form fields (`input`/`select`/`textarea`) must have an accessible name:
		- Associated `<label>`, or `aria-label`, or `aria-labelledby`.
	- Avoid `aria-hidden="true"` on focusable elements.
	- Use `aria-live` carefully; avoid `assertive` for frequent updates.
	- Provide `aria-describedby` when context is essential (format hints, requirements).

- **Minor**
	- Avoid redundant ARIA on native elements (`<button>`, `<a href>`, native inputs).
	- Avoid `aria-label` that exactly duplicates visible text.

### Keyboard Navigation and Focus

- **Critical**
	- Non-native interactive elements must support keyboard activation (Enter/Space) and be reachable via Tab.
	- Do not remove interactive controls from tab order unintentionally (`tabIndex="-1"`).

- **Major**
	- Modals/dialogs/drawers/popovers:
		- Move focus into the surface when it opens.
		- Trap focus within it when appropriate.
		- Restore focus to the trigger when it closes.
	- Composite widgets (menus, tabs, listboxes, radio groups):
		- Ensure expected arrow-key navigation where an ARIA composite widget pattern is being implemented.

- **Minor**
	- Do not suppress visible focus indication (`outline: none`) without a `:focus-visible` replacement.
	- Avoid unnatural tab order due to manual `tabIndex` values.

### Screen Reader Compatibility

- **Major**
	- Important dynamic updates (errors, status, counts) should be announced (`aria-live` or `role="status"`) when not otherwise perceivable.
	- Loading states should be communicated (`aria-busy` and/or a live region update).
	- Icons/SVG conveying meaning must have an accessible name (`aria-label`, `<title>`, or appropriate `role`).

- **Minor**
	- Images should have `alt` text (or empty alt for decorative). If uncertain, report as Medium confidence.
	- Decorative icons/images should be hidden from AT (`aria-hidden="true"`).

### UI Framework Signals

- **Major**
	- Interactive state must be reflected to ARIA when state is exposed:
		- expanded/closed -> `aria-expanded`
		- selected -> `aria-selected`
		- checked -> `aria-checked`
	- User-triggered UI surfaces (panels/dialogs) must include focus management (move focus in, restore focus out).

### Color and Contrast (static signals only)

- **Minor**
	- Flag only when both foreground and background colors are explicitly set in the diff and are likely low contrast.
	- Prefer design system tokens over raw hex/rgb values.
