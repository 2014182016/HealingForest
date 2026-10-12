-- Healing Forest framework foundation.
-- Command value factory. Returned records have no engine identity; caller must validate content-specific rules.
-- Execution: Server model or transport value. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class Command: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type Command: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "Command"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local support = dependencies.FrameworkSupport
    local api = {}
    function api.Validate(value)
        if type(value) ~= "table" then return false, "RECORD_REQUIRED" end
        if type(value.sessionId) ~= "string" or value.sessionId == "" then return false, "INVALID_SESSIONID" end
        if type(value.epoch) ~= "number" then return false, "INVALID_EPOCH" end
        if type(value.commandId) ~= "number" then return false, "INVALID_COMMANDID" end
        if type(value.action) ~= "string" or value.action == "" then return false, "INVALID_ACTION" end
        return true
    end
    function api.New(values)
        if type(values) ~= "table" then return nil, "VALUES_REQUIRED" end
        local value = { expectedVersions = {} }
        for key, child in pairs(values) do value[key] = support.Copy(child) end
        local valid, reason = api.Validate(value)
        if not valid then return nil, reason end
        return value
    end
    return api
end
