-- Healing Forest framework foundation.
-- Participant value factory. Returned records have no engine identity; caller must validate content-specific rules.
-- Execution: Server model or transport value. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class Participant: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type Participant: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "Participant"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local support = dependencies.FrameworkSupport
    local api = {}
    function api.Validate(value)
        if type(value) ~= "table" then return false, "RECORD_REQUIRED" end
        if type(value.id) ~= "string" or value.id == "" then return false, "INVALID_ID" end
        if type(value.role) ~= "string" or value.role == "" then return false, "INVALID_ROLE" end
        return true
    end
    function api.New(values)
        if type(values) ~= "table" then return nil, "VALUES_REQUIRED" end
        local value = { epoch = 1, connected = false, ready = false, slots = {}, selectedSlot = 1, actionState = "Idle", version = 1 }
        for key, child in pairs(values) do value[key] = support.Copy(child) end
        local valid, reason = api.Validate(value)
        if not valid then return nil, reason end
        return value
    end
    return api
end
