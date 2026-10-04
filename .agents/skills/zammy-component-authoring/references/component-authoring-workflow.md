# Component authoring workflow

This reference defines the mutation workflow for `zammy-component-authoring`. The fixed Editor MCP server alias is `zammy_editor`.

## Safety preflight

Before every component mutation:

1. Confirm the requested owner Entity, Component operation, property path, and reference target. Treat a missing or ambiguous value as unresolved.
2. Invoke the `zammy-entity-inspection` Skill and carry forward the confirmed owner `instanceId`, hierarchy context, and relevant Component evidence. Do not identify a Component by display name when more than one candidate exists.
3. Call `gameframework.list_entity_components` for the owner Entity. Use its `componentInstanceId`, `displayName`, `type`, and `systemType` values as the current Component identity evidence.
4. When a Component property is involved, call `gameframework.get_component_properties` with the confirmed owner and Component IDs. Omit `propertyPaths` for a visible-property inventory; when exact paths are already confirmed, pass a non-empty list of up to 500 unique `propertyPaths` for a targeted read. Use only returned `propertyPath` and `propertyType` values.
5. Call `scene.get_dirty_state` before mutation. Automatic save requires an active, loaded scene with a non-empty project-relative `path`; stop before mutation when that condition is not met.

If any prerequisite fails, returns incomplete data, or leaves more than one possible target, stop and report the missing evidence.

## Add a component

1. Call `gameframework.get_addable_components` with the owner `instanceId`.
2. Require `canAddComponents: true` and find one exact component entry whose `availability` is `enabled`. The entry's `menuPath` is the only valid value for the next call.
3. Call `gameframework.add_component` with `entityInstanceId` and that exact `menuPath`. Do not construct a path from `componentType` or `componentSystemType`.
4. Treat each returned `addedComponents[].componentInstanceId` as authoritative. If the result contains multiple components and the request does not identify which one to configure, stop rather than choosing by name.
5. Read back `gameframework.list_entity_components` and identify the selected Component by its returned `componentInstanceId`. Then read `gameframework.get_component_properties` before any property or reference update.

Never call `add_component` with a menu path that was absent, disabled, or hidden in the current addable result.

## Set serialized properties

1. Select the confirmed Component `componentInstanceId` from the current component list. Read the visible property inventory when the requested serialized paths are not yet known; otherwise use `propertyPaths` for a targeted read.
2. Match each requested change to a returned `propertyPath` and `propertyType`. Do not infer nested paths from display names or treat a `propertyValues` key as type evidence by itself.
3. Use `gameframework.set_component_properties` with only `entityInstanceId`, `componentInstanceId`, and the requested `properties` map.
4. The generic property setter supports only the contract's Boolean, Integer, Float, String, Enum, Vector2, Vector3, Vector4, Color, Rect, Bounds, and Quaternion property types. Use a dedicated reference tool for ObjectReference properties.
5. Call `gameframework.get_component_properties` again, using `propertyPaths` for the changed paths when they are known, and verify every requested path and value in the returned `properties` and `propertyValues`. Do not claim success from the setter result alone. A targeted query must return `truncated: false`.

## Set or clear an asset reference

1. Confirm the owner Entity, owner Component, and ObjectReference-typed `propertyPath` from inspection and property read-back.
2. Require an exact project-relative `assetPath` supplied or otherwise confirmed by the request. This workflow does not guess an asset from a display name. Pass `null` only for an explicit clear request.
3. Call `gameframework.set_component_asset_reference` with `ownerEntityInstanceId`, `ownerComponentInstanceId`, `propertyPath`, and `assetPath`.
4. For assignment, require the returned `asset` descriptor to be non-null and consistent with the requested path. For clear, require the returned `asset` to be null.
5. Read back the component properties and verify the reference property before saving.

## Set or clear an Entity reference

1. Confirm the target Scene Entity with the `zammy-entity-inspection` Skill and carry forward its `entityInstanceId`. If `kind: component` is requested, inspect the target's Component list and carry forward its `componentInstanceId`.
2. Confirm that the owner's property is ObjectReference-typed.
3. Call `gameframework.set_component_entity_reference` with the owner IDs, `propertyPath`, and a target containing the confirmed `kind` and target `entityInstanceId`. Include `componentInstanceId` only for `kind: component`.
4. Pass `target: null` only for an explicit clear request. For assignment, verify the returned target descriptor and resolved instance/type fields.
5. Read back the owner's component properties and verify the reference before saving.

The supported target kinds are `entity`, `game_object`, `transform`, and `component`. Do not substitute a GameObject name for a confirmed target ID.

## Unknown component mutation outcome

If a component mutation loses its response, query `editor.get_tool_execution` by `toolCallId`, or use `editor.list_tool_executions` with the exact tool name and call start time when the ID is unavailable. Do not repeat an add, remove, property, or reference mutation while the execution is `Running` or `CancelRequested`; follow the shared bounded polling policy.

After the execution has ended, re-read the current Entity component list and, when applicable, the exact property paths. Treat `Succeeded` as requiring read-back, and inspect provider `recovery` before deciding what to do for `Failed`, `Cancelled`, `TimedOut`, or `Interrupted`. Never reuse a stale `componentInstanceId` after reload. Allow at most one retry only when the current read-back proves that the expected postcondition was not achieved, the target is uniquely identified again, and no matching execution is active. For remove or clear operations, an absent Component or reference is already the expected success state and must not be retried.

## Remove a component

1. Inspect the owner component list and confirm the exact Component `componentInstanceId` to remove. If display names are duplicated or the deletion scope is unclear, stop.
2. Call `gameframework.remove_component` with `entityInstanceId` and `componentInstanceId`.
3. Require the result's `removedComponent.componentInstanceId` to match the requested ID.
4. Read back `gameframework.list_entity_components` and verify that the removed ID is absent. Do not call a property read for a Component that no longer exists.

## Read-back, save, and handoff

After every successful add, property, reference, or remove operation:

1. Complete the operation-specific component list/property read-back above.
2. Call `scene.save` with its empty input object. Require `saved: true` and, when returned, `scene.isDirty: false`.
3. Call `scene.get_dirty_state` again and report the active scene path and final dirty state.
4. If the mutation or read-back fails, do not call `scene.save`; report the failure and any known changed state instead of claiming rollback.

When handing off to another Skill, include the owner `instanceId`, component ID, operation, menu/property/reference evidence, read-back result, save result, final dirty state, and any unresolved stop reason.
