---
name: zammy-component-authoring
description: "Add, remove, and configure supported Components on Scene Entities through Editor MCP."
---

# ZammySmith Component authoring

## Use this skill

1. Use this Skill for adding, removing, or configuring a supported Component on a Scene Entity.
2. Read `references/component-authoring-workflow.md` before invoking an authoring tool.
3. Before every mutation, delegate Entity identity and hierarchy inspection to the `zammy-entity-inspection` Skill and use the fixed Editor MCP alias `zammy_editor`.
4. Use only identifiers and property evidence confirmed by inspection or the current tool results.
5. Complete the operation-specific read-back and active-scene save workflow from the reference before reporting success.

## Component boundaries

- Use the current Component identity returned by Editor MCP, including `componentInstanceId`, `displayName`, `type`, and `systemType`.
- Serialized Component properties and references belong to this Skill. Scene, prefab, asset, and project-file changes are outside its direct authoring scope.

## Reference map

- Read `references/component-authoring-workflow.md` for preflight evidence, current MCP schemas, operation-specific procedures, read-back, automatic saving, and stop conditions.
