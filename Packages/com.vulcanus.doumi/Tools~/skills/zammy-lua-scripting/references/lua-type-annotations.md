# EmmyLua type annotation workflow

## Purpose

Use EmmyLua annotations when the Lua language server cannot reliably infer a variable, function boundary, table shape, or union type. An annotation is a Lua comment and must describe the actual runtime contract; it must not be used to hide an incorrect implementation.

The syntax follows the [official EmmyLua annotation documentation](https://github.com/EmmyLuaLs/emmylua-analyzer-rust/blob/main/docs/emmylua_doc/annotations_EN/README.md).

## Annotation selection

- `---@type Type`: declare the type of a local variable or expression.
- `---@param name Type`: declare a function parameter type.
- `---@return Type`: declare a function return type.
- `---@class Name` with `---@field name Type`: describe a structured table.
- `---@alias Name Type`: name a reusable union, enum-like set, or function type.
- Use union and optional types when the runtime value can have more than one valid shape, such as `string | nil`.
- Use array or generic forms only when they describe the actual collection contract.

## When to annotate

Add annotations before implementation when:

1. A function parameter has no reliable call-site type.
2. A function has conditional, multiple, optional, or otherwise unclear return values.
3. A local has no initializer, starts as `nil`, or receives an unknown API/field result.
4. A table's fields are accessed across functions or modules and inference cannot preserve its shape.
5. A callback or event handler is part of a known framework contract.

Skip annotations for a local whose primitive type is obvious from a literal initializer unless the annotation communicates an intentional union or public contract.

## ZammySmith workflow

1. Identify whether the script is Server or Client logic.
2. Query `zammy_docs` for unknown ZammySmith API types instead of guessing them.
3. Add annotations at uncertain locals and function boundaries before writing dependent code.
4. Keep annotations consistent with the project API contract.
5. Run `lua.check_syntax` after creating or modifying the Lua file.
6. Treat annotation problems as code issues to resolve in the same `.lua` file; do not modify Unity serialized files to compensate.

## Filename-coupled `this` annotation

When a script uses `local this = __CREATOR__.new()`, the type before `: MetaTables` must match the script filename basename without its `.lua` extension or directory path.

```lua
---@type PlayerController: MetaTables
local this = __CREATOR__.new()
```

If `PlayerController.lua` is renamed to `EnemyController.lua`, change the annotation to `---@type EnemyController: MetaTables` in the complete source before calling `gameframework.write_lua_script`. Do not leave the old filename, include the extension, or infer a type from an ambiguous path. `write_lua_script` writes source to its supplied `luaScriptPath`; it does not provide a filename rename argument.

## Examples

### Framework service and callback parameter

```lua
---@type PlayerController: MetaTables
local this = __CREATOR__.new()

---@type sg.ServiceApi
local serviceApi

---@param deltaTime number
function this.OnUpdate(deltaTime)
    serviceApi = this.serviceApi
end
```

### Structured table and function boundary

```lua
---@class HealthState
---@field current number
---@field maximum number

---@param state HealthState
---@return boolean
local function isAlive(state)
    return state.current > 0
end
```

### Optional result

```lua
---@param key string
---@return string | nil
local function findName(key)
    return names[key]
end
```

Do not use these examples as definitions of undocumented ZammySmith APIs. Confirm project-specific types through Docs MCP and the connected server's live `tools/list` contract.
