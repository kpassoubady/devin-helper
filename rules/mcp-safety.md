# MCP Safety Rules
<!-- Applies unconditionally, even with --dangerously-skip-permissions -->

**All MCP write operations (create, update, delete, close, post notes) require explicit user confirmation.**

Before any MCP mutation: stop, show the tool name, target record, and all field values, then ask `Proceed? (yes/NO)`. Default is NO. Only proceed on clear affirmative ("yes", "y", "confirm"). Read-only MCP calls need no confirmation.
