---
name: zammy-ui-authoring
description: "Create and place supported GameFramework UI controls in scene hierarchies through Editor MCP."
---

# ZammySmith UI authoring

## Use this skill

1. Use this Skill for creating a supported GameFramework UI control and placing it in a Scene hierarchy.
2. Read `references/ui-authoring-workflow.md` before invoking a UI mutation tool.
3. Before every mutation, delegate Scene and Entity parent identity inspection to the `zammy-entity-inspection` Skill. Use the fixed Editor MCP alias `zammy_editor` and stop when the evidence is incomplete or ambiguous.
4. Use the current `gameframework.create_ui_control` contract and treat its returned `instanceId` as the identity for dependent calls.
5. Use the RectTransform contract in `references/ui-authoring-workflow.md` for anchor, pivot, size, and anchored-position changes; use local/world Transform tools only for their documented coordinate-space semantics.
6. Read back UI-owned hierarchy, transform, and Component evidence, save the active scene when required by the reference, and hand off final runtime verification.

## UI boundaries

- `UIEntity` belongs to UIService canvas space. Keep screen controls, WorldCanvas content, and world-target tracking behavior distinct.
- `TargetTracker` is a world-target tracking behavior with distance and on-screen conditions; a screen-control result does not prove that it is configured.
- This Skill creates and places standard UI controls; serialized Component properties and references belong to the `zammy-component-authoring` Skill.
- UI editor-state completion and runtime completion are separate. Hand off to the `zammy-playtest-debugging` Skill for the latter.

## Reference map

- Read `references/ui-authoring-workflow.md` for current MCP schemas, parent preflight, hierarchy and transform operations, read-back, automatic saving, delegation, Playtest handoff, and stop conditions.
