---
name: zammy-entity-inspection
description: "Inspect ZammySmith Entities, hierarchy, Components, properties, and local/world transforms before mutation."
---

# ZammySmith Entity inspection

## Use this skill

1. Use this Skill before any GameFramework Entity mutation that depends on an existing Scene object, or when the user requests Entity inspection.
2. Read `references/entity-inspection-workflow.md` before inspecting a target.
3. Choose selection, name discovery, or listing from the confirmed request context, then carry forward confirmed Entity, parent, Component, and property identifiers.
4. Treat every returned `instanceId` and dependent Entity or Component ID as valid only for the current Editor session, never as a durable identity.
5. After an Editor reload or restart, or whenever the current Editor session cannot be confirmed, discard all previously returned IDs and repeat discovery before any dependent read or mutation.
6. Treat `gameframework.set_selection` as an auxiliary Scene mutation. Call it only when the user explicitly requests a selection change and read the selection back afterward.

## Inspection boundaries

- This Skill is read-first. Stop when a name, parent relationship, Component, property, or coordinate-space interpretation is ambiguous.
- Editor-returned IDs are session-scoped. Do not reuse a pre-reload `instanceId`, `parentInstanceId`, `componentInstanceId`, or tree child ID; re-inspect from the target's confirmed selection, name, or bounded inventory instead.
- Keep the Entity `entityInstanceId`/`instanceId` distinct from the attached Component `componentInstanceId`; never use one identifier in the other's tool argument.
- Keep the public Entity descriptor distinct from its backing Unity `GameObject`, `Transform`, and attached `Component` evidence.
- Use RectTransform inspection for UI layout evidence; do not infer anchors, pivot, size, or layout drivers from a local Transform result.
- Report an inactive Scene Entity, a runtime root, and a Template asset as separate classifications; an inactive flag alone does not prove either of the latter two.
- A Palette item or Prefab is an asset original, while a Hierarchy result is a Scene instance. Keep a Prefab asset path separate from the Scene instance ID and hierarchy evidence, and do not use asset evidence as a substitute for a Scene inspection result.

## Reference map

- Read `references/entity-inspection-workflow.md` for discovery choices, current MCP schemas, hierarchy and Component inspection, transform evidence, selection policy, and handoff format.
