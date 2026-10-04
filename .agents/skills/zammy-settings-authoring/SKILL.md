---
name: zammy-settings-authoring
description: "Read and safely update GameFramework game settings and input bindings through Editor MCP."
---

# ZammySmith Settings authoring

## Use this skill

1. Use this Skill for reading or changing GameFramework game, input, Chat, DataTable, Environment, Language, Layer collision, Tag/Layer, or Zone settings.
2. Read `references/settings-authoring-workflow.md` before invoking a settings mutation tool.
3. Use the fixed Editor MCP alias `zammy_editor` and read the current settings before every mutation.
4. Build the smallest payload from confirmed current values, then read back the same settings and compare the requested result.
5. Hand off runtime-impact verification to the `zammy-playtest-debugging` Skill only when the user requests it or the acceptance criterion requires it.

## Settings boundaries

- Use only the settings fields, collection operations, and constraints documented by the current workflow reference and live MCP contract.
- Settings asset persistence is distinct from Scene persistence; do not use a Scene save as a substitute for settings read-back.
- Stop after a failed mutation, read-back mismatch, or unresolved target instead of guessing values or starting runtime verification.

## Reference map

- Read `references/settings-authoring-workflow.md` for current MCP schemas, field constraints, action and binding selection, read-back, Playtest handoff, and stop conditions.
