# UI authoring workflow

This reference defines the mutation workflow for `zammy-ui-authoring`. The fixed Editor MCP server alias is `zammy_editor`.

## Safety preflight

Before creating or otherwise mutating a UI control:

1. Confirm the requested control type, optional name, parent intent, and transform values. Treat an unsupported or ambiguous value as unresolved.
2. Invoke the `zammy-entity-inspection` Skill and carry forward the active Scene evidence. If `parentInstanceId` is supplied, inspect that exact Entity and carry forward its `instanceId`, `kind`, `hierarchyPath`, and Scene context.
3. Confirm that a supplied parent is an Entity allowed by the requested UI control's parent rules. ScreenCanvas, including AnchoredCanvas and MainCanvas, is supported. Do not substitute a name, hierarchy guess, or Scene root for a missing parent ID.
4. Call `scene.get_dirty_state` before mutation. Automatic saving requires a loaded active scene with a non-empty project-relative path.
5. Use the current Editor MCP snapshot as the schema source. Do not infer aliases from natural-language control names or from an older PRD example.

If any prerequisite is missing, incomplete, or ambiguous, stop before mutation and report the missing evidence.

## Create a UI control

Call `gameframework.create_ui_control` with:

- required `controlType`: exactly one of `button`, `slider`, `scrollbar`, `scroll_view`, `dropdown`, `toggle`, or `tmp_input_field`;
- optional `name`: the requested root GameObject name, only when supplied;
- optional `parentInstanceId`: the confirmed parent Entity instance ID, validated against the control's parent rules.

When `parentInstanceId` is omitted, rely on the factory's active Scene anchored ScreenCanvas default. Treat the returned `parentInstanceId` as the resolved parent Entity evidence, including the ScreenCanvas when the factory supplies it. If the result is `null`, report that exact value and do not interpret it as evidence that the control is at the Scene root.

Require a successful result containing `name`, `instanceId`, `kind`, `activeSelf`, `scenePath`, `hierarchyPath`, `type`, `systemType`, `isLuaBound`, `controlType`, and `parentInstanceId`. Verify that the result's `controlType` matches the request. Carry the returned `instanceId` forward as the only identity for all follow-up calls.

Do not retry with an invented enum value, replace `tmp_input_field` with an unconfirmed `input` alias, or find the newly created control by name.

## Verify hierarchy and placement

After creation:

1. Call `gameframework.get_entity_context` with the returned control `instanceId`.
2. Call `gameframework.get_entity_tree` with a confirmed root ID and a `maxDepth` in the supported range `0..20` when descendant hierarchy evidence is required.
3. Confirm the returned control ID, `parentInstanceId`, `hierarchyPath`, `scenePath`, and `kind` against the request and create result.

If the control must be moved after creation, call `gameframework.move_entity` with the returned control `instanceId` and a parent ID confirmed by inspection. Use `parentInstanceId: null` only when the user explicitly requested a Scene-root move. Require the result's `instanceId`, `parentInstanceId`, and `hierarchyPath` to match the requested placement, then repeat the relevant context or tree read-back.

## RectTransform authoring

`gameframework.get_rect_transform` and `gameframework.set_rect_transform` address
Entities with a RectTransform, including screen UI and world-space UI. Inspect the
target with `get_rect_transform` before editing and use a freshly queried
`instanceId`.

The setter accepts optional `anchorMin`, `anchorMax`, `pivot`, `sizeDelta`, and
`anchoredPosition` pairs, or `anchoredPosition3D` including local Z. Supply at least one field. The two anchored-position forms are mutually exclusive. All values must be finite; explicit `null` is invalid. A 2D position preserves Z.

```json
{
  "instanceId": 12345,
  "anchorMin": [0, 0],
  "anchorMax": [1, 1],
  "pivot": [0.5, 0.5],
  "sizeDelta": [-40, -60],
  "anchoredPosition": [0, 0]
}
```

Values are final serialized layout values. Omitted fields remain unchanged, and
changing anchors or pivot does not promise to preserve visual bounds. With
stretched anchors, `sizeDelta` is relative to the anchor span rather than an
absolute width or height. Results include calculated `rectSize`, derived
`localPosition`, Canvas render mode, and `layoutDrivers` with owner IDs, CLR type
metadata, controlled property flags, and detection source.

Before editing, inspect native driven properties and active `LayoutGroup`,
`ContentSizeFitter`, and `AspectRatioFitter` settings. Conflicting requests fail
before changing any requested field. Known layout controllers are detected even
before their first rebuild; disabled controllers and children excluded by
`ILayoutIgnorer` follow the UI layout rules. Unknown controllers and screen-space
root Canvases use a conservative mask. Native masks use Unity 2022.3's internal
`drivenProperties` getter; if it cannot be read, a present driver is treated as
controlling all properties. A native snapshot may remain stale until Unity's next
layout pass, so inspect the identified controller instead of repeatedly resending
the edit.

These tools do not force Canvas/layout rebuilds, disable controllers, or poll.
Read-back verifies current serialized values and coordinate conversion, not future
animation or arbitrary script updates. Waiting for asynchronous changes and a subsequent re-query remain the caller Skill's responsibility. No disk save is implicit: edits record Undo, mark the scene dirty, and retain prefab instance
overrides. Review the result, then use `scene.save` for the active scene.

For layout read-back, require the result's `instanceId` to match the target and
compare the requested fields with `get_rect_transform` values, including
`layoutDrivers`. Apply the existing MCP recovery contract when the operation fails,
is cancelled, times out, or loses its connection.

## Set and verify local/world transform

For non-layout Transform placement, call `gameframework.set_local_transform` with
the returned control `instanceId` and only the requested fields:

- `localPosition`: exactly three numbers `[x, y, z]`;
- `localRotationEuler`: exactly three numbers `[x, y, z]` in degrees;
- `localScale`: exactly three numbers `[x, y, z]`.

Both existing local/world Transform setters retain their coordinate semantics. For
RectTransform targets they convert position to serialized anchored coordinates and
verify the result; rotation and scale remain usable when those properties are not
driven. World-space UI is not rejected just because it has a RectTransform.

Do not send `position`, world-space fields, or omitted fields with guessed defaults.
Require the result's `instanceId` to match the created control and use the returned
Transform values as read-back evidence. For UI layout values, use the RectTransform
workflow above. If an independent inspection is required, use
`gameframework.get_local_transform` or `gameframework.get_world_transform` through
the inspection Skill rather than inventing a field name.

## Inspect components and delegate configuration

Call `gameframework.list_entity_components` with the created control `instanceId` after hierarchy and transform operations. Use the returned `componentInstanceId`, `displayName`, `type`, and `systemType` as current Component evidence.

When a serialized UI property or reference must be configured:

1. Select the confirmed owner Entity and Component IDs from the current Component evidence.
2. Call `gameframework.get_component_properties` for the selected Component when property evidence is needed.
3. Hand off the owner `instanceId`, `componentInstanceId`, requested operation, and returned `propertyPath`/`propertyType` evidence to the `zammy-component-authoring` Skill.
4. Let Component authoring perform the property or reference mutation, read-back, and save. Do not duplicate its serialized-property schema or call its mutation tools from this Skill.

If the component is not uniquely identified or the requested property is not present in current read-back, stop rather than selecting by display name or guessing a nested path.

## Unknown UI mutation outcome

If UI creation, movement, or transform mutation loses its response, query `editor.get_tool_execution` by `toolCallId`, or use `editor.list_tool_executions` with the exact tool name and call start time when the ID is unavailable. Do not repeat the mutation while `Running` or `CancelRequested`.

After the execution has ended, re-read the active-scene Entity context/tree, parent, hierarchy path, transform, and component evidence. Treat `Succeeded` as requiring read-back; for `Failed`, `Cancelled`, `TimedOut`, or `Interrupted`, inspect provider `recovery` before any recovery decision. Never reuse a stale control `instanceId` after reload or recreate a control by name.

Allow at most one retry only when the current active-scene read-back proves that the requested control or placement is absent, the parent and scene are uniquely confirmed again, no matching execution is active, and the original authorization still applies. If the read-back is ambiguous, do not delete, recreate, save, or repeat a Component Skill operation.

## Read-back and automatic save

For UI-owned create, move, and transform operations:

1. Complete the operation-specific context/tree/transform/component read-back.
2. Call `scene.save` with its empty input object only when the active scene is loaded and has a non-empty project-relative path.
3. Require `saved: true` and, when returned, `scene.isDirty: false`.
4. Call `scene.get_dirty_state` again and report the final active scene path and dirty state.

If read-back fails, the active scene is unsaved, `scene.save` reports `saved: false`, or the final dirty state remains dirty, do not claim that the UI-owned operation is fully saved. Do not repeat a Component Skill save unless that Skill reports its own failure and the user explicitly requests recovery.

## Optional runtime verification handoff

When the user explicitly requests runtime verification of the UI change, hand off to the `zammy-playtest-debugging` Skill with:

- created control `instanceId` and `controlType`;
- resolved parent ID and hierarchy path;
- transform request and read-back values;
- component list and any Component Skill property/reference result;
- active scene save result and final dirty state;
- any unresolved limitation or skipped optional configuration.

The Playtest Skill owns `editor.get_play_state` and `console.get_logs`. This Skill does not call those tools directly. If runtime verification was not requested, UI read-back and required save evidence complete the UI authoring workflow; report editor-state completion without claiming runtime behavior was verified. Do not start Test Play or require Console evidence for an authoring-only request.

If runtime verification was requested but Playtest is unavailable or incomplete, report the UI editor-state result separately and mark the requested runtime criterion `unverified`.

## Stop conditions

Stop before mutation or final success when any of the following occurs:

- `controlType` is unsupported or cannot be resolved to the exact enum;
- the explicit parent cannot be confirmed as an Entity allowed by the control's parent rules;
- the create result is unsuccessful or its ID/control type/parent does not match;
- hierarchy, transform, or component read-back is missing or inconsistent;
- a component or property ID/path/type is ambiguous or guessed;
- the active scene cannot be saved, saving fails, or the final dirty state remains dirty;
- Component authoring is unavailable for requested property/reference work;
- Playtest/Console verification requested by the user is unavailable or has not completed.
