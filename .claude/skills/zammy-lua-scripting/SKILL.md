---
name: zammy-lua-scripting
description: "Create, explain, validate, and safely edit ZammySmith Lua scripts with ZammySmith MCP tools. Use for ZammySmith .lua authoring, Lua API lookup, Lua diagnostics, and related Agent workflows."
---

# ZammySmith Lua authoring

## Use this skill

1. Use this Skill for ZammySmith Lua authoring, ScriptObject exposed values, Lua asset assignment, or syntax diagnostics.
2. Read `references/lua-authoring-workflow.md` before any create, read, assign, edit, validation, or delete workflow.
3. Read `references/lua-type-annotations.md` when the task requires EmmyLua annotations or project-specific type guidance.

## Lua authoring boundaries

- Use the Editor MCP Lua lifecycle workflow for source operations; do not use builtin file reads to obtain target-project Lua source.
- Confirm whether an existing Lua asset is Custom or Official/Package before mutation. Official/Package assets remain read-only until a supported Custom copy is confirmed.
- Preserve the relative order of existing ScriptObject exposed members when modifying source, and stop when it cannot be confirmed.
- When a Lua filename changes, update the `this` annotation to the new basename before `gameframework.write_lua_script`, using `---@type <FileName>: MetaTables`.
- Use content-hash-guarded writes and the bounded stale-conflict retry defined in the workflow reference.
- Prefer small, non-overlapping `gameframework.patch_lua_script` operations for local changes, especially in large existing Lua files; use `gameframework.write_lua_script` only for a necessary, safely manageable complete-source replacement.
- When calling `gameframework.patch_lua_script`, keep `oldText` and `newText` exact, including the selected source block's trailing newline when one exists. Keep `endLine` at the last content line and preserve the file's existing LF or CRLF style.
- Before changing `__EX_VARIABLE__` declarations for Inspector configuration, record each target ScriptObject's existing exposed-variable baseline. After syntax validation, require the same instance's keys, types, and existing relative order to pass the bounded synchronization gate in the workflow reference before setting values.
- Run `lua.check_syntax` for every created or modified Lua file before reporting completion.
- In findings, distinguish `source-observed`, `docs-confirmed`, `editor-observed`, `runtime-observed`, and `unconfirmed` evidence; when they conflict, report the discrepancy and prefer live source/Editor/runtime evidence.
- When one Lua asset is shared by ServerScriptObject and ClientScriptObject, report each ScriptObject's `scriptKind` and execution role separately. Verify cross-boundary RPC signatures with the workflow reference and report CallServer/CallOwner sender-receiver trace pairs without inserting diagnostic logs by default.

## Runtime model

- Treat `this` as the current Lua instance table, `this.scriptObject` as the ScriptObject API receiver, and `this.serviceApi` as the Service access point.
- Keep game rules, validation, rewards, Inventory, and DataStore work on ServerScriptObject Entities. Keep input, HUD, camera, and local presentation on ClientScriptObject Entities.
- Event is local to the same execution environment. Use Network Call APIs when communication crosses the Server/Client boundary.
- Prefer Inspector settings, Expose Variables, and provided Devices when they satisfy the requirement; use Lua for behavior that configuration cannot express.
- A `ScriptObject` is an Entity that executes a LuaScript; keep the Entity instance, Lua source asset, and Unity GameObject/Component evidence separate.
- DataStore, Leaderboard, Products, and Creator Hub are runtime/API or external-operation concerns. Do not claim that the current Editor MCP tools directly create or operate those services.

## Reference map

- Read `references/lua-authoring-workflow.md` for lifecycle procedures, exposed values, binding, content hashes, read-back, syntax validation, and stop conditions.
- Read `references/lua-type-annotations.md` for EmmyLua syntax, annotation selection, filename-coupled `this` rules, and examples.
