# Entity authoring workflow

This reference defines the mutation workflow for `zammy-entity-authoring`. The fixed Editor MCP server alias is `zammy_editor`.

## Safety preflight

Before every Entity mutation:

1. Confirm the requested operation and scope. Treat an unspecified parent, coordinate space, or deletion scope as unresolved rather than guessing.
2. Invoke the `zammy-entity-inspection` Skill and read its inspection workflow. Carry forward the confirmed `instanceId`, `parentInstanceId`, scene path, hierarchy path, and any Component or binding evidence.
3. Use the inspection result as the identity source. A duplicated or ambiguous name is not sufficient evidence for a mutation.
4. Call `scene.get_dirty_state` before mutation. Automatic saving requires a loaded active scene with a non-empty project-relative `path`; stop before mutation when that condition is not met.
5. Stop if any prerequisite call fails, returns incomplete data, finds more than one candidate, or does not establish the required parent or target context.

Use `gameframework.get_entity_context` for the parent context and `gameframework.get_entity_tree` when the requested hierarchy depth is explicit. The inspection Skill owns the discovery and evidence details; this Skill consumes its confirmed handoff.

For `create_entity`, inspect the requested parent when one is supplied, then create the Entity with the supported `name`, `kind`, optional `concreteType`, and optional `parentInstanceId` fields. When `parentInstanceId` is omitted, non-UI Entities are created at the active Scene root and UI Entities use the active Scene UI service. The `other` kind requires a compatible concrete type. Use a separate `move_entity` call only when a subsequent reparent operation is explicitly requested.

## Create and duplicate

### Create

Call `gameframework.create_entity` with:

- required `name` and `kind`
- optional `concreteType` only when the requested concrete type is one of the snapshot enum values
- optional `parentInstanceId` only when the parent Entity has been confirmed

The successful result contains `name`, `instanceId`, `kind`, `activeSelf`, `scenePath`, `hierarchyPath`, nullable `type`, `systemType`, `isLuaBound`, and `parentInstanceId`. Treat the returned `instanceId` and resolved `parentInstanceId` as authoritative. Do not call a follow-up tool by guessing the new Entity's name.

### Duplicate

After inspecting the source Entity, call `gameframework.duplicate_entity` with the confirmed source `instanceId`. Capture the returned descriptor and new `instanceId`; use that new ID for all follow-up operations. The duplicate includes the source hierarchy and attached Components and preserves the concrete Entity type. Do not identify the duplicate from its generated name.

## Prefab instantiate

1. Confirm the project-relative `prefabAssetPath` supplied by the user or an authoritative asset handoff. Do not construct a path from a guessed name.
2. Inspect the optional destination parent with the `zammy-entity-inspection` Skill. A supplied `parentInstanceId` must identify a valid scene Entity; omit it when the prefab belongs at the scene root.
3. Call `gameframework.instantiate_prefab` with `prefabAssetPath` and only the requested optional `parentInstanceId`, `localPosition`, `localRotationEuler`, and `localScale` fields. Each supplied vector must contain exactly three numbers.
4. Treat the returned `instanceId`, `prefabAssetPath`, `scenePath`, `hierarchyPath`, parent, transforms, and contained `entities` as authoritative evidence. Read back the relevant context/tree and compare the requested parent and transform values.

Stop when the asset path is unavailable, the parent is ambiguous, the target is in Prefab Stage, the tool reports an unsupported placement, or the result does not identify the instantiated root.

## Connected prefab instance deletion

1. Inspect the target with the `zammy-entity-inspection` Skill and confirm that the `instanceId` is the connected prefab instance root, not a child or ordinary GameObject. Confirm the exact deletion scope before proceeding.
2. Do not use this operation for a prefab asset, Prefab Stage content, or an unconnected root.
3. Call `gameframework.destroy_prefab_instance` with only the confirmed root `instanceId`.
4. Require `deleted: true` and preserve the returned prefab path, scene/hierarchy path, parent, transforms, and contained `entities` as deletion evidence. Since the root no longer exists, do not attempt a post-delete context read on that ID; verify absence through the appropriate inspection query when available.

## Move and hierarchy verification

1. Inspect the target and destination parent with the `zammy-entity-inspection` Skill.
2. Confirm that the target is not the destination itself or an invalid descendant move. If the evidence is insufficient, stop.
3. Call `gameframework.move_entity` with the target `instanceId` and the confirmed destination `parentInstanceId`. Pass `null` only when the user explicitly requests the scene root. This operation preserves the Entity's world transform.
4. Verify the result's `parentInstanceId`, `hierarchyPath`, scene path, and any required context/tree read-back. The returned parent ID must match the requested parent ID or explicit root value.

## Local transform

1. Inspect the target and obtain its local transform evidence.
2. For a RectTransform layout request involving anchors, pivot, size, or anchored position, route `gameframework.set_rect_transform` through the RectTransform contract in the `zammy-ui-authoring` Skill instead of treating local Transform fields as layout fields.
3. Otherwise call `gameframework.set_local_transform` with the confirmed `instanceId` and only the requested fields among `localPosition`, `localRotationEuler`, and `localScale`. Each supplied vector must contain exactly three numbers.
4. Call `gameframework.get_local_transform` for read-back. Compare each requested field with the resulting local-space value; do not use world-space or RectTransform values as a substitute.

The successful mutation result also reports `localPosition`, `localRotationEuler`, and `localScale` along with the Entity descriptor. Preserve those values in the handoff evidence.

## World transform

1. Inspect the target and obtain its world transform evidence.
2. Call `gameframework.set_world_transform` with the confirmed `instanceId` and only the requested fields among `worldPosition` and `worldRotationEuler`. Each supplied vector must contain exactly three numbers.
3. Call `gameframework.get_world_transform` for read-back. Compare each requested field with the resulting world-space value.

The successful mutation result also reports `worldPosition`, `worldRotationEuler`, `lossyScale`, `forward`, `up`, and `right`. Treat the direction and lossy-scale fields as returned evidence, not as additional mutation inputs.

## Unknown Entity mutation outcome

If create, duplicate, prefab instantiate, delete, move, or transform loses its response, query `editor.get_tool_execution` by `toolCallId`, or use `editor.list_tool_executions` with the exact tool name and call start time when the ID is unavailable. Do not repeat the mutation while the execution is `Running` or `CancelRequested`.

After the execution has ended, re-inspect the current Entity tree/context and compare the confirmed `scenePath`, `hierarchyPath`, parent, prefab asset, and transform evidence. Treat `Interrupted` as outcome-unknown and rediscover current IDs after reload; never reuse an old `instanceId`. Allow at most one retry only when the authoritative read-back proves that the expected postcondition was not achieved, the target/parent is uniquely confirmed again, and no matching execution is active. For delete operations, an absent target is already the expected success state and must not be retried. If the read-back finds zero or multiple plausible targets for a create, move, or transform decision, stop without deleting, recreating, or saving.

## Delete confirmation and read-back

1. Inspect the target's context and hierarchy. Inspect components or properties when they can reveal script bindings, references, or other deletion-sensitive relationships.
2. Confirm the exact target `instanceId` and deletion scope. `delete_entity` removes the complete GameObject hierarchy, attached Components, and child Entities. If the target, hierarchy, binding, or reference state is ambiguous, do not call `gameframework.delete_entity`.
3. Call `gameframework.delete_entity` only after confirmation.
4. Require `deleted: true` in the result and verify that the target is no longer discoverable or readable through the appropriate inspection call. Report any remaining reference or verification gap instead of claiming success.

## Dirty state, save, and handoff

After a successful mutation:

- Read back the relevant `gameframework.get_entity_context`, `gameframework.get_entity_tree`, or transform result using the same basis as the request.
- Call `scene.save` with its empty input object. Require `saved: true` and, when returned, `scene.isDirty: false`.
- Call `scene.get_dirty_state` again and report the active scene path and final dirty state.
- If the mutation or read-back fails, do not call `scene.save`; if saving reports `saved: false` or the final dirty state remains dirty, do not claim that the Entity operation is fully saved.
- Do not use filesystem operations to edit or repair the scene, prefab, or serialized asset.

When handing off to another Skill, include the operation, returned `instanceId`, `parentInstanceId` when applicable, descriptor paths, coordinate space, requested and read-back values, dirty state, save result, and any unresolved gap or stop reason.
