---
name: zammy-editor-operations
description: "Execute explicitly requested ZammySmith Editor menu actions through Editor MCP."
---

# ZammySmith Editor operations

## Use this skill

1. Use this Skill only for an explicitly requested generic ZammySmith Editor menu action.
2. Read `references/editor-operations-workflow.md` before invoking the menu operation.
3. Use the fixed Editor MCP alias `zammy_editor` and confirm the exact visible menu action before calling it.
4. Treat generic menu execution as high-risk and stop when the Editor state, requested action, or downstream result is ambiguous.

## Ownership boundaries

- Do not use this generic operation when a dedicated Entity, Component, Settings, AssetBox, Palette, or Playtest Skill owns the requested action.
- A successful menu invocation is not proof that an asynchronous domain operation completed; hand off downstream verification to the owning Skill.

## Reference map

- Read `references/editor-operations-workflow.md` for the current MCP schema, state preconditions, exact input handling, result verification, handoff, and stop conditions.
