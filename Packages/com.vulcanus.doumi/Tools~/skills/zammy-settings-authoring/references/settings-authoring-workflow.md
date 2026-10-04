# Settings authoring workflow

This reference defines the mutation workflow for `zammy-settings-authoring`. The fixed Editor MCP server alias is `zammy_editor`.

## Safety preflight

Before any settings mutation:

1. Confirm whether the request targets game settings or an input binding, and identify the exact requested field or binding change.
2. Call the corresponding read Tool with its empty input object.
3. Require a successful result with a project-relative `assetPath`. Treat a missing or ambiguous asset identity as unresolved.
4. Use only field names, action names, binding indices, and binding metadata returned by the current read result.
5. Do not call `scene.get_dirty_state` or `scene.save` as a substitute for settings asset read-back. These Tools operate on scenes, while the settings Tools write the referenced settings assets directly.

If the read Tool fails, the asset path is unavailable, or the requested target cannot be uniquely matched, stop before mutation.

## Read and update game settings

Call `gameframework.get_game_settings` with `{}` and preserve the returned values as the current baseline. The supported fields are:

- `gravity`: exactly three finite numbers `[x, y, z]`;
- `contactOffset`: a finite number greater than `0`;
- `fixedTimeOnClient`: a finite number greater than `0`;
- `gameChattingEnabled`: a boolean.

Construct `gameframework.set_game_settings` with only the fields explicitly requested. At least one field is required by the Tool contract. Do not send the unchanged fields merely to complete the object and do not invent a field alias.

Require the mutation result to contain the same `assetPath` and the complete resulting settings payload. Verify each requested field against the requested value. Then call `gameframework.get_game_settings` again and verify the same fields from the persisted read result. Report the asset path, before values, requested changes, mutation result, and final read-back.

If the mutation result or final read-back changes an unrequested field unexpectedly, stop and report the mismatch instead of continuing to Playtest.

## Read and update an input binding

Call `gameframework.get_input_settings` with `{}` and select exactly one action list:

- `official` maps to `officialActions`;
- `additional` maps to `additionalActions`.

`systemActions` can be inspected for context but cannot be passed to `gameframework.set_input_binding`. Within the selected list:

1. Match the exact requested `actionName`.
2. Match the exact returned `bindingIndex`; it is zero-based and must be present in that action's `bindings` array.
3. Confirm the current binding metadata before changing it. Do not identify a binding by display name alone.
4. Confirm that the requested key resolves to a Unity `KeyCode` string.
5. Include `compositePart` only when the current binding is a composite binding and the requested child is confirmed. The only valid values are `up`, `down`, `left`, and `right`.

Call `gameframework.set_input_binding` with `actionScope`, exact `actionName`, exact `bindingIndex`, `key`, and the confirmed optional `compositePart` when required. Require the result's `assetPath`, scope, action name, index, `oldKey`, `newKey`, and `compositePart` to match the selected binding and request.

Call `gameframework.get_input_settings` again. Locate the same action in the same scope and verify the changed binding using the returned binding index and current key representation. For a composite binding, retain and report the mutation result's `compositePart`; do not infer an unreturned child field from a display name or serialized string.

If the action is missing, the binding index is out of range, the scope is unsupported, the composite child is ambiguous, or the key cannot be resolved, stop before calling the mutation Tool.

## Chat settings

Call `gameframework.get_chat_settings` with `{}` and preserve its `assetPath` and `gameChattingEnabled`. When changing the value, call `gameframework.set_chat_settings` with only the requested boolean `gameChattingEnabled`. Require the returned asset path and value to match, then call the get Tool again for read-back.

## DataTable settings

Call `gameframework.get_data_table_settings` with `{}` before editing. Preserve the returned `assetPath`, serialized table order, unique `key`, and nullable `csvAssetPath` for every entry.

Call `gameframework.edit_data_table_settings` with one operation from `add`, `insert`, `remove`, `move`, or `set`. Indices are zero-based. `add` and `insert` require a unique `key` and an existing CSV TextAsset `csvAssetPath`; `move` requires `index` and `toIndex`; `remove` requires `index`; `set` requires `index` and a key, with an optional CSV path. Require the complete returned table collection and then verify it with `gameframework.get_data_table_settings`.

## Environment settings

Call `gameframework.get_environment_settings` with `{}` before changing any environment field. Build `gameframework.set_environment_settings` from only the requested fields: `skyboxMaterialPath`, ambient/fog fields, or bloom/color adjustment fields. Use `null` only to clear `skyboxMaterialPath`, preserve four-component color arrays, and follow the live schema's enum and numeric range constraints for `fogMode`, distances, threshold, intensity, scatter, contrast, and saturation. Verify the returned complete payload and repeat the get Tool.

## Language settings

Call `gameframework.get_language_settings` with `{}` before changing language settings. `gameframework.set_language_settings` accepts any requested subset of `displayLanguage`, `playTestLanguage`, and the paired `supportLanguage` plus `isSupported` fields. Do not send `isSupported` without `supportLanguage`. Verify `assetPath`, the selected languages, and the complete support-language collection with the get Tool.

## Layer collision settings

Call `gameframework.get_layer_collision_settings` with `{}` before changing a collision pair. Use the returned active Unity layer indices to call `gameframework.set_layer_collision` with `layerA`, `layerB`, and `allowCollision`; each index must be in `0..31`. Verify both `layers` and normalized `ignoredPairs` from the mutation result and a repeated get Tool.

## Tag and Layer settings

Call `gameframework.get_tag_layer_settings` with `{}` before editing. Preserve built-in and user-defined entries separately. Call `gameframework.edit_tag_layer_settings` with `collection: "tag"` or `"layer"` and one operation from `add`, `rename`, or `remove`; `newName` is required only for `rename`. Never mutate built-in entries. Verify the complete tags/layers result and repeat the get Tool.

## Zone settings

Call `gameframework.get_zone_settings` with `{}` before changing matching or entry settings. Call `gameframework.set_zone_settings` with at least one requested field among `startType`, `minPlayerCount`, `maxPlayerCount`, `recruitmentTime`, and `playerWaitTime`. Use only `Match` or `FreeEntry` for `startType`, positive player counts, and non-negative time values. Verify the returned `assetPath` and complete values with the get Tool.

## Unknown settings mutation outcome

If a settings mutation loses its response, query `editor.get_tool_execution` by `toolCallId`, or use `editor.list_tool_executions` with the exact tool name and call start time when the ID is unavailable. Do not repeat the mutation while `Running` or `CancelRequested`.

After the execution has ended, call the corresponding settings get Tool again and compare the same `assetPath`, requested fields, binding index, collection key, or pair indices. Treat `Succeeded` as requiring persisted read-back. For `Failed`, `Cancelled`, `TimedOut`, or `Interrupted`, inspect provider `recovery` and stop when the asset identity or any requested value is ambiguous. Settings mutations do not use Scene save as recovery.

Allow at most one retry only when the current get result proves that none of the requested fields changed, the same settings asset and target metadata are confirmed, no matching execution is active, and the original authorization still applies. An unexpected change to an unrequested field blocks retry and requires reporting the discrepancy.

## Runtime handoff

Settings read-back is the default completion evidence. When the user requests runtime verification or the setting change has an explicit runtime behavior acceptance criterion, hand off to the `zammy-playtest-debugging` Skill with:

- settings asset `assetPath`;
- operation type: game setting or input binding;
- exact field or scope/action/index/composite part;
- before value, mutation result, and final read-back;
- the runtime behavior that must be checked.

The Playtest Skill owns `editor.get_play_state`, `editor.play`, `editor.pause`, `editor.stop`, and `console.get_logs`. This Skill does not call those Tools directly. If runtime verification was requested but Playtest is unavailable or reports a failure, report the settings mutation as persisted but do not report the runtime acceptance criterion as complete.

## Stop conditions

Stop before mutation or before runtime handoff when any of the following occurs:

- the initial get Tool fails or returns no usable `assetPath`;
- a requested game settings field is unsupported or violates its numeric/boolean constraint;
- the requested action scope is not `official` or `additional`;
- the exact action name or binding index is missing or ambiguous;
- a composite binding child is not confirmed;
- the key cannot be resolved to a Unity `KeyCode`;
- the mutation result is unsuccessful or does not match the requested target;
- final get read-back does not contain the requested value;
- an unrequested field or binding changes unexpectedly;
- requested runtime verification cannot be completed.
