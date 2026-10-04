# Entity list contract

`gameframework.list_entities` returns compact identities only:
`instanceId`, `name`, and `kind`. Names are not unique. Use the returned
`instanceId` with `gameframework.get_entity_context` for scene/hierarchy paths,
active state, type information, and parent ID. Other inspection tools retain
their existing descriptors.

## Pagination

- Request `{}` or `{ "kind": "ui" }` for the first page.
- Each page contains at most 10,000 matching Entities. Smaller lists normally
  finish in one call; exactly 10,000 fit in one page if the byte budget allows.
- A 512 KiB serialized JSON budget can split a page earlier, including lists
  below 10,000 Entities with long or heavily escaped names. The budget reserves
  space for page metadata and leaves headroom below the 1 MiB IPC frame limit.
- Always inspect `hasMore`. When true, pass `nextCursor` as `cursor` with the
  same `kind` filter. `nextCursor` is null when complete.
- `returnedCount` is the page size; `totalMatches` is the complete filtered
  count. Ordering remains hierarchy path, then instance ID.
- Cursors are opaque and valid only for an unchanged ordered compact list and
  filter. `CursorInvalidated` requires restarting without a cursor; discard
  accumulated pages. Do not persist cursors across Editor sessions.
- A single identity that cannot fit fails with `EntityListEntryTooLarge`,
  avoiding a non-advancing cursor or a silent omission. The existing tool error
  wrapper uses `InvalidToolArguments` with this reason in its message.

Consumers that previously read detailed fields directly from `list_entities`
must request `get_entity_context`. Fetch subsequent pages only when the task
requires the complete list.

## Entity tree

`gameframework.get_entity_tree` uses direct Transform children in Edit mode,
matching the base runtime initial-child discovery rule without rebuilding or
mutating runtime parent/child relationships. Only direct child Entities appear.
Inactive children are included in sibling order; non-Entity branches are not
traversed or flattened.
In Play mode, the tool retains runtime child relationships because initialized
logical trees may differ from their Transform hierarchy. This is not a runtime
initialization simulation (service-specific initialization is not invoked).
`maxDepth` remains 0..20; 0 returns only the root.

## Entity context parent

`gameframework.get_entity_context` resolves `parentInstanceId` from the direct
parent Entity in the Transform hierarchy in Edit mode. If the direct parent
is not an Entity or is absent, it returns null without searching higher ancestors.
In Play mode, it uses the runtime parent relationship without a Transform fallback.
Neither path modifies parent/child relationships. A null parent ID means no parent was
resolved by this rule, not necessarily that the Entity is at the Scene root.

## Lua patch mismatch diagnostics

`gameframework.patch_lua_script` still requires the content hash and exact
`oldText` (including whitespace and line endings) to match before any write.
An old-text mismatch keeps the `LuaScriptPatchMismatch` message prefix and now
includes the zero-based patch index, requested line range, first differing
zero-based UTF-16 offset, one-based source line/UTF-16 column, both UTF-16
lengths, differing code units, and escaped previews of at most 33 code units
per side. Spaces, tabs, CR/LF, and invisible formatting characters are escaped.
`<END>` denotes the end of the selected text, not necessarily end of file.
Previews are bounded and may be truncated; re-read the source to retry with
the exact text and current hash. No whitespace normalization, automatic retry,
or partial application is performed. Invalid ranges and overlaps retain their
existing diagnostics; these validation failures occur before any file write.

## RectTransform authoring

`gameframework.get_rect_transform` and `gameframework.set_rect_transform` address
Entities with a RectTransform, including screen UI and world-space UI. The setter
accepts optional `anchorMin`, `anchorMax`, `pivot`, `sizeDelta`, and
`anchoredPosition` pairs, or `anchoredPosition3D` including local Z. Supply at
least one field. The two anchored-position forms are mutually exclusive.
All values must be finite; explicit null is invalid. A 2D position preserves Z.

Example `gameframework.set_rect_transform` arguments (use a freshly queried ID):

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

Values are final serialized layout values. Omitted fields remain unchanged;
changing anchors or pivot does not promise to preserve visual bounds. With
stretched anchors, `sizeDelta` is relative to the anchor span, not an absolute
width/height. Results include calculated `rectSize`, derived `localPosition`,
Canvas render mode, and `layoutDrivers` with owner IDs, CLR type metadata,
controlled property flags, and detection source.

Both existing local/world Transform setters retain their coordinate semantics.
For RectTransform targets they convert position to the serialized anchored
coordinates and verify the result. Rotation and scale remain usable when those
properties are not driven. World-space UI is not rejected just because it has
a RectTransform.

Before editing, native driven properties and active standard LayoutGroup,
ContentSizeFitter, and AspectRatioFitter settings are inspected. Conflicting
requests fail before changing any requested fields. Known layout controllers
are detected even before their first rebuild; disabled controllers and children
excluded by `ILayoutIgnorer` are handled according to the UI layout rules.
Unknown layout controllers and screen-space root Canvases use a conservative
mask. Native masks use Unity 2022.3's internal `drivenProperties` getter; if it
cannot be read, a present driver is conservatively treated as controlling all
properties. A native snapshot may remain stale until Unity's next layout pass.
Inspect the identified controller instead of repeatedly resending the edit.

These tools do not force Canvas/layout rebuilds, disable controllers, or poll.
Read-back verifies current serialized values and coordinate conversion, not
future animation or arbitrary script updates. Waiting for asynchronous changes
and subsequent re-query remain the caller skill's responsibility. No disk save
is implicit: edits record Undo, mark the scene dirty, and retain prefab instance
overrides; use `scene.save` for the active scene after reviewing the result.
Failures use the existing MCP recovery contract.

`DoumiMcpRectTransformTests` covers anchor conversion, layout conflicts before
mutation, independent rotation/scale, input validation, World Canvas coordinates,
and scene/prefab persistence. Run these EditMode tests in Unity Editor; source
inspection alone does not establish that the persistence regression is fixed.
