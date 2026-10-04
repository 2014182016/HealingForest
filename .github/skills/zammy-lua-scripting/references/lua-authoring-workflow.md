# ZammySmith Lua authoring workflow

## Scope

Use this workflow when an Agent needs to create, explain, inspect, modify, or validate a ZammySmith `.lua` file.

Use connected MCP servers' live `tools/list` schemas and prefer the ZammySmith Docs/Editor tools for API and Editor behavior. Do not invent Lua APIs or Editor behavior when the live contract or documentation is unavailable.

## Workflow

### Common preparation

1. Identify the target project-relative `.lua` path, whether the script is Server or Client logic, and whether the asset is Custom or Official/Package.
2. Read an existing Lua file with `gameframework.read_lua_script`, providing exactly one of `luaScriptPath` or `scriptInstanceId`. Treat the returned `assetPath`, `text`, `contentHash`, and `lineCount` as the authoritative read result.
3. If an existing asset is Official/Package, stop until a supported Custom copy is confirmed. This workflow does not copy assets through filesystem operations or invent an Editor copy operation.
4. If the ScriptObject exposes members, record their existing relative order from authoritative source or Editor evidence before editing. Preserve that order in the requested change; do not reorder existing members without an explicit request. Stop when the order cannot be confirmed.
5. Query the connected Docs MCP when a Lua API, event, service, or project behavior is unknown. Do not invent a project-specific type or lifecycle contract.
6. Read `references/lua-type-annotations.md` when a local, function boundary, table shape, or callback type is unclear. Add EmmyLua annotations before dependent implementation when the type is not unambiguously inferred.

### Evidence provenance and shared asset roles

Use an explicit evidence label when reporting a Lua conclusion:

- `source-observed`: source text, `assetPath`, `contentHash`, or `lineCount` returned by `gameframework.read_lua_script`.
- `docs-confirmed`: API or behavior confirmed through the connected ZammySmith Docs MCP.
- `editor-observed`: ScriptObject binding, Entity identity, or `scriptKind` returned by an Editor MCP tool.
- `runtime-observed`: behavior confirmed from an explicitly available Play mode/runtime result.
- `unconfirmed`: the required source, docs, Editor, or runtime evidence is unavailable.

Live source/Editor/runtime evidence takes precedence over stale or conflicting documentation, but the discrepancy must remain visible in the handoff. A syntax-check success is diagnostic evidence only; it does not prove runtime behavior or RPC routing.

The Lua `assetPath` identifies a source asset, not its execution role. If the same asset is assigned to more than one ScriptObject, call `gameframework.get_script_object_context` for each confirmed ScriptObject and report its Entity identity, `scriptKind` (`server` or `client`), and execution role separately. Do not collapse the bindings into one role because their source path is equal.

### New Lua asset and ScriptObject binding

1. If a ScriptObject Entity is required, delegate its creation to `zammy-entity-authoring` and require a `server_script` or `client_script` `scriptInstanceId` in the handoff. This Skill does not claim `gameframework.create_entity` ownership.
2. Call `gameframework.create_lua_script` with an existing Unity asset `directory` and filename-only `name`. Treat returned `assetPath` and `assetName` as authoritative and stop if creation fails.
3. Call `gameframework.read_lua_script` with the returned `luaScriptPath` to obtain the current source and `contentHash`.
4. Run `lua.check_syntax` for the created project-relative path. Do not assign an invalid source.
5. After a successful syntax result, call `gameframework.assign_lua_script` with the handed-off `scriptInstanceId` and returned `assetPath`.
6. Call `gameframework.get_script_object_context` with that instance ID and confirm the expected `scriptKind` and matching `luaScript.assetPath`.

### Existing Lua modification

1. Immediately before changing an existing asset, call `gameframework.read_lua_script` again and use its latest `contentHash` as `expectedContentHash`.
2. Reconfirm that the target is the approved Custom asset. If the returned path or origin does not match the handoff, stop without writing.
3. If the filename is changing and the source contains `local this = __CREATOR__.new()`, derive the new type name from the filename basename without `.lua` and update the paired `---@type <FileName>: MetaTables` annotation. If the pair or new filename is ambiguous, stop without writing.
4. Preserve the existing relative order of exposed members in the patch. If the requested change would reorder them, stop unless the user explicitly requested the reorder and the relevant behavior is confirmed.
5. Prefer `gameframework.patch_lua_script` for a local change. Patches use 1-based inclusive line ranges, must not overlap, and must provide `oldText` that exactly matches the source read for each range, including whitespace, the original CRLF/LF line endings, and any trailing newline.
6. `gameframework.patch_lua_script` has a strict newline contract: `oldText` must contain the exact trailing line terminator after the selected source block when the source has one. If the selected block ends at EOF without a line terminator, do not invent one. Keep `endLine` at the last content line of the 1-based inclusive range. Preserve the source file's existing LF or CRLF style in both `oldText` and `newText`; Do not trim, remove, or normalize the terminator while constructing a patch. Do not normalize line endings.
7. Do not use `gameframework.write_lua_script` for a large existing Lua file merely because composing one complete replacement is convenient. Split the change into small, non-overlapping patches ordered from the lowest affected line to the highest, and reread the source and hash before applying them if another operation could have changed the file. This reduces lost-update and large-replacement risk.
8. Use `gameframework.write_lua_script` only when the complete source must be replaced and the file is safely manageable for a full replacement. It accepts the confirmed `luaScriptPath`, complete source `text`, and latest `expectedContentHash`; it does not rename the asset by itself. If a large file requires many unrelated edits, prefer several guarded patches or an explicitly supported atomic change-set operation when available.
9. If patch or write reports a stale-hash conflict, reread the source, rebuild the requested patch or complete source including the filename-coupled annotation, and retry once. If the retry conflicts, stop without forcing the write.
10. After a successful patch or write, call `gameframework.read_lua_script` and verify the returned source has the new `this` annotation when applicable, the returned `assetPath` is the confirmed target, and the new hash and line count are present.
11. Run `lua.check_syntax` against the changed project-relative path. Confirm `status: "success"`, `isValid: true`, and the same path before reporting completion. A syntax failure stops the workflow; automatic rollback is not attempted.

### Server/Client RPC signature verification

When a request depends on a network call, verify the source signature and the documented contract separately before declaring it valid. Record:

- direction: Client → Server, Server → Client, or Server → owner
- sender ScriptObject identity, source asset path, and `scriptKind`
- API and function name, including `CallServer` or `CallOwner`
- receiver marker/handler such as `__SERVER_CALL__` or `__CLIENT_CALL__`
- target ScriptObject and argument order/types
- `CallOwner` owner ID separately from the target ScriptObject
- `Networked` and route-readiness evidence, or the missing readiness evidence

For `CallServer`, pair the Client sender call with the Server receiver marker/handler. For `CallOwner`, pair the Server sender call with the owner-side Client receiver marker/handler. Treat a missing pair, mismatched marker, target, function, or argument contract as a verification gap. Do not use `lua.check_syntax` alone as RPC signature or route verification.

Report the pair as a trace without changing source by default:

```markdown
### RPC trace pair

- Evidence: `source-observed` | `docs-confirmed` | `editor-observed` | `runtime-observed` | `unconfirmed`
- Sender: <ScriptObject, scriptKind, assetPath, API, function, arguments>
- Receiver: <ScriptObject/marker, scriptKind, target, function, arguments>
- Route readiness: <confirmed evidence or gap>
- Discrepancy/stop reason: <none or returned gap>
```

Insert diagnostic logs only when the user explicitly requests a source mutation for debugging and the normal hash-guarded edit, read-back, and syntax gates are followed.

### Expose declaration synchronization

Apply this procedure when a Lua source edit adds one or more `__EX_VARIABLE__` declarations:

1. Complete the source read-back and `lua.check_syntax` gate before checking Inspector exposure. Keep the confirmed ScriptObject `instanceId` from the handoff; do not discover another target by name.
2. Treat the first `gameframework.get_exposed_variables` result after the MCP source mutation as potentially stale. Expose synchronization runs through `EditorApplication.delayCall`, so wait according to the bounded workflow policy and query the same ScriptObject again.
3. Compare the refreshed `variables` result with the source-observed declarations. Confirm every new variable key, item type, value evidence, and the relative order of existing and new exposed members before configuring a value.
4. Verify the same re-query procedure while the Editor is inactive or unfocused when that state is available for the workflow. Do not infer that delayed processing stopped or completed from window focus alone; use the returned Editor evidence. If progress cannot be observed, report the synchronization state as `unconfirmed`.
5. There is no dedicated expose-refresh MCP tool in the current contract. Do not invent an `editor.execute_menu_item` path or perform an unrelated refresh mutation. Use safe bounded re-reads only; if the new variable is still absent after the recovery window, stop without rewriting the source or applying a guessed exposed value.

### ScriptObject exposed values

Use this workflow for Inspector-exposed values on a Scene ScriptObject Entity. It changes ScriptObject state, not Lua source text, so Lua source hash and syntax validation rules apply only when the same request also edits the `.lua` asset.

1. Use the `zammy-entity-inspection` Skill to confirm the target ScriptObject Entity `instanceId` and Scene context.
2. Call `gameframework.get_exposed_variables` with exactly that `instanceId`. If the preceding Lua source edit added `__EX_VARIABLE__`, complete `Expose declaration synchronization` before treating the result as current. Treat the confirmed `entity` descriptor and `variables` as the current identity, key, item type, and value evidence.
3. For a non-list variable, call `gameframework.set_exposed_variable` with the confirmed `instanceId`, non-empty `variableKey`, and one typed `value` envelope. The envelope may use only the live schema's applicable `boolValue`, `integerValue`, `numberValue`, `stringValue`, `vectorValue`, `colorValue`, `objectInstanceId`, `assetPath`, or `isNull` field.
4. For a list-valued variable, call `gameframework.edit_exposed_list` with the confirmed `instanceId`, `variableKey`, and one operation from `add`, `insert`, `remove`, `move`, or `set`. Use zero-based `index`, `fromIndex`, and `toIndex` only for the operation that requires them. `add` and `insert` may omit `value` to use the item type default; `set` and inserted explicit values must match the inspected item type.
5. Require the mutation result's `entity`, `operation` or `variable`, and value evidence to match the requested target. Call `gameframework.get_exposed_variables` again and verify the changed variable or list element. Do not use a stale pre-synchronization result as read-back evidence.
6. If the target key, item type, typed value, index, or returned ScriptObject identity is missing or ambiguous, stop before mutation.

### Existing Lua asset deletion

1. Confirm the target `luaScriptPath` and obtain the complete candidate `scriptInstanceId` set from Entity inspection or the parent handoff.
2. Call `gameframework.get_script_object_context` for every candidate and compare each returned `luaScript.assetPath` with the deletion target.
3. If any candidate still binds the asset, or the candidate set is not complete, stop and do not call `gameframework.delete_lua_script`.
4. When no binding remains and deletion is confirmed, call `gameframework.delete_lua_script` and require `deleted: true` with the expected returned `assetPath`.
5. Do not automatically unassign, replace, or delete ScriptObjects because the current MCP contract has no Lua unassign operation.

## Unknown Lua mutation outcome

If a create, patch, write, delete, assign, or exposed-value mutation times out, is cancelled, or loses its connection, query `editor.get_tool_execution` by `toolCallId`, or use `editor.list_tool_executions` with the exact tool name and call start time when the ID is unavailable. Do not repeat the mutation while `Running` or `CancelRequested`.

After the execution has ended, re-read the current Lua source, content hash, ScriptObject binding, and exposed values that belong to the requested operation. Treat `Succeeded` as requiring this read-back; for `Failed`, `Cancelled`, `TimedOut`, or `Interrupted`, preserve provider `recovery` and verify residual source or binding state before deciding anything further. Never reuse a stale `instanceId` after an Editor reload.

Allow at most one retry only when the authoritative read-back proves that the expected postcondition was not achieved, the approved Custom asset and current ScriptObject are re-confirmed, no matching execution is active, and the original authorization still applies. For delete or clear operations, an absent asset or binding is already the expected success state and must not be retried. This policy is separate from the existing one-time stale content-hash retry. If source, binding, exposed-member order, or recovery state is ambiguous, stop without rewriting, deleting, or assigning.

### Validation boundaries

Use the connected Editor tools for supported Lua validation and state inspection. Do not call unsupported `lua_lsp.*` MCP tools, and do not use builtin file read, write, or delete operations for Lua assets.

## Boundary handoff

Global MCP, builtin file, Unity state, and preview boundaries are defined in the project-root `AGENTS.md` and are not expanded by this workflow.

This workflow only adds the operation-specific distinction that an existing Lua file is read through `gameframework.read_lua_script` and edited with hash-guarded GameFramework tools, while a new Lua file is created with `gameframework.create_lua_script`, optionally assigned to a ScriptObject, and validated through the connected Editor MCP tools.
