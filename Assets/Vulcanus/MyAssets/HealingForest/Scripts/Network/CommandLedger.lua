-- Healing Forest framework foundation.
-- Session scoped deduplication. Keep records for the full epoch; no unsafe eviction.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class CommandLedger: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type CommandLedger: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "CommandLedger"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local support = dependencies.FrameworkSupport
    ---@type table<string, {command: table, result: table}>
    local records = {}
    local api = {}
    function api.Key(command, participantId)
        -- Length-prefixed string fields prevent delimiter collisions.
        local function part(value) local s = tostring(value); return #s .. ":" .. s end
        return part(command.sessionId) .. part(participantId) .. part(command.epoch) .. part(command.commandId)
    end
    function api.Lookup(command, participantId)
        local entry = records[api.Key(command, participantId)]
        if entry == nil then return nil end
        if not support.Equal(entry.command, command) then return false, "COMMAND_CONTENT_MISMATCH" end
        return support.Copy(entry.result)
    end
    function api.Record(command, participantId, result)
        local key = api.Key(command, participantId)
        local previous = records[key]
        if previous ~= nil and not support.Equal(previous.command, command) then return false, "COMMAND_CONTENT_MISMATCH" end
        records[key] = { command = support.Copy(command), result = support.Copy(result) }
        return true
    end
    return api
end
