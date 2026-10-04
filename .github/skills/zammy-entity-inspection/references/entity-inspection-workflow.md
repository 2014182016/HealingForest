# Entity inspection workflow

This reference defines the read-first inspection procedure for an existing ZammySmith GameFramework Entity. The resulting evidence handoff is consumed by mutation Skills and must contain only values returned by the Editor MCP tools.

## Evidence and identity rules

Keep the Entity `entityInstanceId`/`instanceId` and the attached Component `componentInstanceId` in separate fields. An Entity ID identifies the Scene target used by Entity, hierarchy, and transform tools; a Component ID identifies one Component owned by that Entity and is valid only together with the confirmed Entity ID when reading Component properties. Never substitute a Component ID for an Entity ID, or infer either ID from a display name or hierarchy path.

Use these labels when a handoff combines different evidence sources:

- `editor-observed`: a value returned by the connected Editor MCP.
- `runtime-observed`: a value confirmed from an explicitly available Play mode/runtime result.
- `unconfirmed`: a value or classification for which the required evidence is missing.

Do not present a derived classification as observed unless the supporting fields and current Editor/runtime mode are available.

## 1. Discover the target

Choose one discovery path from the user's confirmed context:

| Confirmed context | First tool | Required follow-up |
| --- | --- | --- |
| Current Unity Editor selection | `gameframework.get_selection` | Confirm the selection contains exactly the intended target. |
| Entity name, optionally with kind | `gameframework.find_entity` | Use the returned `instanceId` and stop if more than one candidate remains. |
| Need a bounded inventory before choosing | `gameframework.list_entities` | Read the compact first page, filter by the confirmed `kind`, follow pagination when needed, then resolve one target by returned identity. |

The fixed Editor MCP alias is `zammy_editor`. Do not select a candidate by a guessed natural-language substring when the tool returns multiple matches; Entity names need not be unique. `gameframework.list_entities` returns compact identities containing `instanceId`, `name`, and `kind`, so a list result is only candidate evidence. Resolve the chosen candidate with `gameframework.get_entity_context` before relying on its `scenePath` or `hierarchyPath`.

When using `gameframework.list_entities`, omit `cursor` or pass `null` for the first page. Keep the same `kind` filter on every follow-up request, record `returnedCount`, `totalMatches`, `hasMore`, and `nextCursor`, and follow `nextCursor` while `hasMore` is true. If `CursorInvalidated` is reported, discard the cursor and restart from the first page. Do not treat a truncated page as a complete inventory.

`gameframework.set_selection` changes Editor selection and is annotated as `scenemutation` with high risk. It is an auxiliary operation only: invoke it only after an explicit user request, with confirmed instance IDs, and call `gameframework.get_selection` afterward to verify the result. Never change selection automatically just to make inspection easier.

## Editor session and ID validity

Every `instanceId` returned by the Editor MCP is valid only within the current Editor session. It is not a durable Entity identity, and an Editor reload or restart may assign a different ID to the same Entity.

If an Editor reload or restart occurred after inspection, or if the current Editor session cannot be confirmed:

1. Treat the previous Entity `instanceId` as stale and do not pass it to any further read or mutation.
2. Discard the associated `parentInstanceId`, `componentInstanceId`, tree child IDs, and any downstream handoff that depends on them.
3. Repeat discovery using the confirmed selection, Entity name/kind, or bounded inventory path from section 1.
4. Confirm the newly returned `name`, `kind`, `scenePath`, `hierarchyPath`, and `instanceId` before repeating context, Component, property, or transform inspection.
5. Stop when rediscovery is ambiguous, the target descriptor no longer matches, or the current session remains unconfirmed.

Never repair a stale ID by guessing from a name, hierarchy position, or a previous handoff. If reload status is unknown, use this reinspection procedure before continuing.

## 2. Confirm hierarchy and parent context

Call `gameframework.get_entity_context` with the confirmed `instanceId`. Record:

- the returned Entity descriptor and `instanceId`
- `parentInstanceId`, including `null` when no parent Entity is resolved. In Edit mode, only the direct Transform parent is checked; `null` does not necessarily mean Scene root.
- the returned `hierarchyPath`

Calculate or report hierarchy depth from the returned path only when the path format provides that evidence. If the user requests a complete descendant view or names an explicit depth, call `gameframework.get_entity_tree` with the target as `rootInstanceId` and the requested `maxDepth` from the valid inclusive range `0..20`. Record the depth used and every relevant child Entity `instanceId`; do not select a depth by guesswork.

Interpret `gameframework.get_entity_tree` according to the current Editor mode. In Edit mode it follows direct Transform children in sibling order and skips non-Entity branches. In Play mode it follows runtime child relationships. The tool is read-only and does not modify hierarchy links.

If a claimed parent does not match `parentInstanceId`, or the tree does not contain the expected parent/child relationship, stop before mutation. Do not repair the hierarchy as part of inspection.

### Bounded hierarchy coverage and repeated structures

When the request asks for repeated-structure counts, first establish complete coverage for the requested scope. Follow every `list_entities` page while `hasMore` is true and record the final page state. For a descendant tree, record the requested `maxDepth` and whether the depth includes the complete requested subtree. Aggregate repeated names, kinds, component types, or other patterns only from the confirmed returned records.

If pagination, `maxDepth`, skipped non-Entity branches, or response truncation leaves possible matches outside the inspected range, report the aggregation as `partial` or `unconfirmed` with the gap. Do not describe a bounded sample as the total Scene inventory.

Keep these classifications separate:

| Classification | Required evidence | Do not infer from |
| --- | --- | --- |
| Inactive Scene Entity | Entity result with inactive state and Scene/hierarchy identity | A missing runtime parent or a Template name |
| Runtime root | Explicit runtime/Play mode evidence that the Entity has no runtime parent | `parentInstanceId: null` from Edit mode, which may only mean no direct Transform parent was resolved |
| Template asset | Project asset evidence identifying a Template starting configuration | An inactive Scene Entity or a runtime root |
| Prefab asset | A returned Prefab asset identity such as `prefabAssetPath` | A Scene instance hierarchy path |
| Scene instance | Returned session-scoped instance ID and Scene/hierarchy evidence | A Palette or Prefab asset path |

When both a Prefab asset and its instantiated Scene target are relevant, report the Prefab asset identity and the Scene instance identity in separate fields. If the required evidence is unavailable, retain `unconfirmed` rather than guessing.

## 3. Inspect components and properties

Call `gameframework.list_entity_components` with the confirmed Entity `instanceId`. Record the relevant Component's `componentInstanceId`, `displayName`, `type`, `systemType`, and `isLuaBound` values.

For a Component property read, call `gameframework.get_component_properties` with both `entityInstanceId` and `componentInstanceId`. Omit `propertyPaths` when an inventory of visible properties is needed. When exact serialized paths are already confirmed, pass a non-empty list of up to 500 unique `propertyPaths` to request only those properties. Use only the returned values:

- `propertyPath` is the canonical path for a later property operation.
- `propertyType` is the type contract for interpreting or writing that property.
- `value` is the observed value and may be scalar, object, array, or `null`.
- `propertyValues` is the path-to-value map returned for a targeted `propertyPaths` query; verify every requested path in this map before handing it off.
- `depth` describes the returned property nesting.
- `truncated` means the visible-property inventory may have been limited by the 500-entry safety cap. It is always `false` for a successful targeted `propertyPaths` query.

If the requested property is absent from `properties` or `propertyValues`, its actual path is ambiguous, or `truncated` prevents confirming it, stop and report the gap. Do not invent a serialized field name from a display label or use a property type inferred from the value alone.

## 4. Read transform spaces explicitly

Call `gameframework.get_rect_transform` for a UI Entity or any Entity known to have a
RectTransform. It is the authority for `anchorMin`, `anchorMax`, `pivot`,
`sizeDelta`, `anchoredPosition`, `anchoredPosition3D`, calculated `rectSize`,
Canvas render mode, and `layoutDrivers`. Do not infer UI layout evidence from a
local Transform result.

Call `gameframework.get_local_transform` and/or `gameframework.get_world_transform`
according to the downstream operation's stated coordinate space.

- Local inspection records `localPosition`, `localRotationEuler`, and `localScale`.
- World inspection records `worldPosition`, `worldRotationEuler`, `lossyScale`, `forward`, `up`, and `right`.
- RectTransform inspection records serialized layout values and the current native/layout driver evidence without forcing a layout rebuild.

Keep RectTransform, local, and world evidence in separate fields in the handoff.
Never substitute a local value for a RectTransform or world value, or vice versa.
Before a transform mutation, state which coordinate system and layout model the
mutation uses and retain the observed `instanceId` and parent context.

## Evidence handoff

Return this Markdown structure to the downstream Skill. Omit fields that were not requested or not returned; do not fill gaps with guesses.

```markdown
## Entity inspection handoff

- MCP alias: `zammy_editor`
- Discovery: `gameframework.get_selection` | `gameframework.find_entity` | `gameframework.list_entities`
- List page evidence: <returnedCount>/<totalMatches>, `hasMore`, `nextCursor`, or `not requested`
- Target name: <returned name>
- Target Entity instance ID (`entityInstanceId`): <returned instanceId>
- Kind: <returned kind>
- Scene path: <returned scenePath>
- Hierarchy path: <returned hierarchyPath>
- Hierarchy depth: <confirmed depth, or `not requested`>
- Parent instance ID: <returned parentInstanceId, or `not requested`>
- Editor session validity: `current session confirmed` | `reinspection required`
- IDs confirmed after latest Editor reload: `yes` | `no` | `reload status unknown`
- Explicit selection change: `yes` | `no`
- Tree maxDepth: <explicit value, or `not requested`>
- Structure aggregation: `complete` | `partial` | `unconfirmed` | `not requested`
- Aggregation scope/evidence: <final pages, maxDepth, truncation, or `not requested`>
- Scene instance classification: `hierarchy-scene-instance` | `unconfirmed`
- Inactive state: `active` | `inactive` | `not returned`
- Runtime root classification: `runtime root` | `not confirmed` | `not requested`
- Template asset evidence: <returned asset evidence, or `not confirmed`>
- Prefab asset path: <returned prefabAssetPath, or `not requested`>

### Components

- Component display name: <returned displayName>
- Component instance ID (`componentInstanceId`): <returned componentInstanceId>
- Owning Entity instance ID (`entityInstanceId`): <same confirmed Entity instanceId>
- Type: <returned type>
- Properties: <propertyPath and propertyType pairs actually returned>
- Truncated: `true` | `false`

### Transform evidence

- RectTransform: <returned anchors, pivot, size, anchored position, rect size, Canvas mode, and layout drivers, or `not requested`>
- Local space: <returned local values, or `not requested`>
- World space: <returned world values, or `not requested`>

### Gaps or stop reason

- <ambiguity, invalid parent, missing component/property path, truncation, or `none`>
```
