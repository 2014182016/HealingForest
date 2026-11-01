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

### Exposed variable change preflight

When an edit adds `__EX_VARIABLE__` declarations and Inspector configuration is in scope, complete this preflight before the first source mutation:

1. Identify every affected ScriptObject `scriptInstanceId` from the confirmed handoff. Call `gameframework.get_script_object_context` for each and verify its `luaScript.assetPath` matches the Lua file being changed.
2. Call `gameframework.get_exposed_variables` with each same `scriptInstanceId`. Record the returned Entity identity and the ordered variables' `key`, `valueType`, `isList`, and `itemType` when list-valued. Keep a separate baseline for every ScriptObject, including when several instances share one Lua asset.
3. If no target instance is in scope, a source-only edit may proceed. Do not claim that Inspector synchronization is confirmed or configure an exposed value until a ScriptObject is identified and checked.

### Existing Lua modification

1. Immediately before changing an existing asset, call `gameframework.read_lua_script` again and use its latest `contentHash` as `expectedContentHash`.
2. Reconfirm that the target is the approved Custom asset. If the returned path or origin does not match the handoff, stop without writing.
3. If the filename is changing and the source contains `local this = __CREATOR__.new()`, derive the new type name from the filename basename without `.lua` and update the paired `---@type <FileName>: MetaTables` annotation. If the pair or new filename is ambiguous, stop without writing.
4. Preserve the existing relative order of exposed members in the patch. If the requested change reorders them, stop unless the user explicitly requested the reorder and the relevant behavior is confirmed.
5. Prefer `gameframework.patch_lua_script` for a local change. Its ranges are 1-based and inclusive, refer to the original source, and must not overlap. Complete the preflight below before each patch call.
6. Do not use `gameframework.write_lua_script` for a large existing Lua file merely because composing one complete replacement is convenient. Split the change into small, non-overlapping patches ordered from the lowest affected line to the highest, and reread the source and hash before applying them if another operation could have changed the file. This reduces lost-update and large-replacement risk.
7. Use `gameframework.write_lua_script` only when the complete source must be replaced and the file is safely manageable for a full replacement. It accepts the confirmed `luaScriptPath`, complete source `text`, and latest `expectedContentHash`; it does not rename the asset by itself. If a large file requires many unrelated edits, prefer several guarded patches or an explicitly supported atomic change-set operation when available.
8. If `gameframework.write_lua_script` reports a stale-hash conflict, reread the source, rebuild the complete source including the filename-coupled annotation, and retry once. If the retry conflicts, stop without forcing the write. For a patch conflict, follow `Patch result decisions` below.
9. After a successful patch or write, call `gameframework.read_lua_script` and verify the intended source change, any new `this` annotation, and the confirmed `assetPath`. For a patch, also confirm the read-back `contentHash` matches the returned hash and that `appliedPatches` matches the submitted patch count.
10. Run `lua.check_syntax` against the changed project-relative path. Confirm `status: "success"`, `isValid: true`, and the same path before reporting completion. A syntax failure stops the workflow; automatic rollback is not attempted.

#### Patch call preflight

This is a caller-side checklist for constructing `gameframework.patch_lua_script` arguments. It does not describe a separate MCP preview or dry-run capability.

| Check | Pass condition |
| --- | --- |
| Target | The latest `gameframework.read_lua_script` result has an `assetPath` matching both the approved Custom asset and `luaScriptPath`. Stop if the path or origin is not confirmed. |
| Conflict guard | Set `expectedContentHash` to the `contentHash` from that same latest read. If another operation may have changed the source since the read, reread it and rebuild the patch. |
| Ranges | Every `startLine` and `endLine` is a valid 1-based inclusive range in the original source, ending on the last content line selected. The patch list is non-empty and its ranges do not overlap. |
| Original text | Each `oldText` exactly matches the source range, including whitespace and the original LF/CRLF terminators and trailing newline when present. Do not add a newline when the selected source ends at EOF without one. |
| Replacement text | Each `newText` preserves the file's LF or CRLF style and does not normalize line endings or reorder existing exposed members unless explicitly requested and confirmed. |

The live schema permits an empty `oldText`; use it only when the intended range and insertion are valid under the current tool contract. Do not infer additional patch or preview behavior from that allowance.

#### Patch result decisions

| Result | Next action |
| --- | --- |
| Successful response | Confirm `assetPath` matches the target and `appliedPatches` equals the number submitted. Follow the read-back and syntax checks above; compare the read-back `contentHash` with the returned hash and verify the intended source text. |
| Explicit stale-hash conflict | Reread the latest source, re-confirm the approved Custom target and original request, then rebuild the ranges, `oldText`, `newText`, and `expectedContentHash`. Retry once. If the retry conflicts or the patch cannot be rebuilt safely, stop without forcing the write. |
| Timeout, cancellation, or lost response | Follow `Unknown Lua mutation outcome`: look up the execution and read back the source to determine whether the patch took effect. Do not call the mutation again while its execution is active. If the desired change is already present, continue with success verification; retry only when the postcondition is absent and every existing retry condition is met. |
| Other failure | Preserve any returned `failureStage`, `completedStages`, `changeState`, `recovery`, and `rollbackStatus`, then reconcile the actual source. Do not assume it was a hash conflict or retry from the old arguments. |
| Source changed but syntax check failed | Report the source mutation and syntax failure separately, then stop follow-up Lua operations. Do not claim an automatic rollback. |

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

Report the pair as a trace without changing the source by default:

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

1. Complete `Exposed variable change preflight` before the source mutation for every target ScriptObject whose Inspector values are in scope.
2. After the source mutation, call `gameframework.read_lua_script` and confirm the intended declarations and target `assetPath`. Then run `lua.check_syntax`; continue only when `status: "success"`, `isValid: true`, and the returned path matches.
3. Immediately call `gameframework.get_exposed_variables` using each baseline `scriptInstanceId`. Verify `entity.instanceId` and the available Scene/Entity identity against that baseline. If the instance changed, disappeared, or refers to a different target, stop and re-resolve the target before any value mutation.
4. The result is synchronized only when every expected new key appears exactly once, its `isList` state and applicable type match the source declaration, and every baseline key still appears exactly once in its original relative order. Compare scalar `valueType` through an authoritative Lua expose type mapping; for lists compare `itemType` with the declared item type. Do not compare Lua tokens and CLR type names as raw strings. A null or unsupported type, duplicate or missing key, changed existing type/list shape, or reordered baseline keys leaves synchronization unconfirmed. Existing Inspector values are observations; the Lua default does not have to equal a saved Inspector value.
5. Use the first post-edit result when it passes all checks. Only when a new key is absent, wait before querying the same instance again. Use one immediate read followed by at most three retries after 0.5, 1, and 2 seconds. This caps the wait at 3.5 seconds while allowing deferred Editor import/synchronization work to run. Do not issue rapid repeated reads or infer readiness from Editor window focus. A visible type, order, or identity mismatch is a stop condition.
6. If a new key remains absent after the bounded schedule, report `동기화 미확인`, stop value configuration, and do not rewrite the Lua source or guess a value. Report source mutation, syntax validation, expose synchronization, and value configuration as separate outcomes. No dedicated expose-refresh MCP tool exists; do not invent an `editor.execute_menu_item` path or perform unrelated refresh mutations.
7. After synchronization passes, use `gameframework.set_exposed_variable` only for a confirmed scalar and a typed envelope matching its verified type. For a list, follow `ScriptObject exposed values` and use `gameframework.edit_exposed_list`. Re-query the same instance after a successful value change and verify the requested value.

| Situation | Next action |
| --- | --- |
| First result contains all new keys with matching identity, type, and baseline order | Continue immediately to value configuration. |
| First result lacks a new key, then a later bounded retry matches | Continue using the matching result. |
| A new key remains absent after all retries | Report `동기화 미확인`; do not set a value or rewrite source. |
| A new key is present but its type, list shape, or baseline order differs | Stop and report the mismatch; do not set a value. |
| ScriptObject identity changes or its instance ID is no longer valid | Re-resolve the instance and source binding before continuing. |
| A new declaration is list-valued | Use the list workflow; do not call `gameframework.set_exposed_variable`. |

### ScriptObject exposed values

Use this workflow for Inspector-exposed values on a Scene ScriptObject Entity. It changes ScriptObject state, not Lua source text, so Lua source hash and syntax validation rules apply only when the same request also edits the `.lua` asset.

1. Use the `zammy-entity-inspection` Skill to confirm the target ScriptObject Entity `instanceId` and Scene context.
2. Call `gameframework.get_exposed_variables` with exactly that `instanceId`. If the preceding Lua source edit added `__EX_VARIABLE__`, complete `Expose declaration synchronization` before calling a setter. Treat the confirmed `entity` descriptor and `variables` as the current identity, key, type, item type, and value evidence.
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

If a creation, patch, write, delete, assign, or exposed-value mutation times out, is canceled, or loses its connection, query `editor.get_tool_execution` by `toolCallId`, or use `editor.list_tool_executions` with the exact tool name and call start time when the ID is unavailable. Do not repeat the mutation while `Running` or `CancelRequested`.

After the execution has ended, re-read the current Lua source, content hash, ScriptObject binding, and exposed values that belong to the requested operation. Treat `Succeeded` as requiring this read-back; for `Failed`, `Cancelled`, `TimedOut`, or `Interrupted`, preserve provider `recovery` and verify residual source or binding state before deciding anything further. Never reuse a stale `instanceId` after an Editor reload.

Allow at most one retry only when the authoritative read-back proves that the expected postcondition was not achieved, the approved Custom asset and current ScriptObject are re-confirmed, no matching execution is active, and the original authorization still applies. For delete or clear operations, an absent asset or binding is already the expected success state and must not be retried. This policy is separate from the existing one-time stale content-hash retry. If source, binding, exposed-member order, or recovery state is ambiguous, stop without rewriting, deleting, or assigning.

### Validation boundaries

Use the connected Editor tools for supported Lua validation and state inspection. Do not call unsupported `lua_lsp.*` MCP tools, and do not use builtin file read, write, or delete operations for Lua assets.

## Boundary handoff

Global MCP, builtin file, Unity state, and preview boundaries are defined in the project-root `AGENTS.md` and are not expanded by this workflow.

This workflow only adds the operation-specific distinction that an existing Lua file is read through `gameframework.read_lua_script` and edited with hash-guarded GameFramework tools, while a new Lua file is created with `gameframework.create_lua_script`, optionally assigned to a ScriptObject, and validated through the connected Editor MCP tools.
