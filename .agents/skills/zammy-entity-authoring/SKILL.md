---
name: zammy-entity-authoring
description: "Create and safely edit ZammySmith Entities, hierarchy, prefabs, and transforms through Editor MCP."
---

# ZammySmith Entity authoring

## Use this skill

1. Use this Skill for Entity creation, duplication, prefab placement/removal, reparenting, deletion, or local/world transform changes.
2. Read `references/entity-authoring-workflow.md` before invoking an authoring tool.
3. Before every mutation, delegate target and context inspection to the `zammy-entity-inspection` Skill. Use the fixed Editor MCP alias `zammy_editor` and stop when the evidence is incomplete or ambiguous.
4. Use returned `instanceId` values for dependent calls; never rediscover a created or duplicated object by name.
5. Call `scene.get_dirty_state` before mutation. After a successful read-back, save only a loaded active Scene with a non-empty project-relative path through `scene.save`, then verify `saved: true` and final `scene.isDirty: false`.

## Entity and release boundaries

- Mutations target active-Scene Entity instances. A Palette item or Prefab is an asset original, and a Template is a Project starting configuration; none is interchangeable with a Hierarchy instance.
- Route RectTransform layout requests to the RectTransform contract in the `zammy-ui-authoring` Skill; use local/world Transform setters only for their coordinate-space semantics.
- `Save`, Test Play, `Build`, and `Publish` are separate outcomes. This Skill owns Entity editor mutation and its requested scene-persistence evidence only.
- Device, Item, Buff, DataStore, Leaderboard, Products, and Creator Hub behavior is outside the current Entity MCP mutation contract.

## Reference map

- Read `references/entity-authoring-workflow.md` for preflight inspection, current MCP schemas, operation-specific calls, read-back, deletion confirmation, save handling, handoff evidence, and stop conditions.
