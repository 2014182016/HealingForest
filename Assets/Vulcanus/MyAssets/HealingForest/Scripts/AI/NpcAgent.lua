-- Healing Forest framework foundation.
-- NpcAgent value factory. Returned records have no engine identity; caller must validate content-specific rules.
-- Execution: Server model or transport value. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class NpcAgent: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type NpcAgent: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "NpcAgent"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local support = dependencies.FrameworkSupport
    local api = {}
    function api.Validate(value)
        if type(value) ~= "table" then return false, "RECORD_REQUIRED" end
        if type(value.id) ~= "string" or value.id == "" then return false, "INVALID_ID" end
        if type(value.kind) ~= "string" or value.kind == "" then return false, "INVALID_KIND" end
        return true
    end
    function api.New(values)
        if type(values) ~= "table" then return nil, "VALUES_REQUIRED" end
        local value = { version = 1, state = "Entering", awareness = 0, behavior = "Idle" }
        for key, child in pairs(values) do value[key] = support.Copy(child) end
        local valid, reason = api.Validate(value)
        if not valid then return nil, reason end
        value.behaviors = value.behaviors or {}
        if value.kind == "Customer" or value.kind == "Target" then value.behaviors.CustomerBehavior = "Entering" end
        if value.kind == "Target" then value.behaviors.TargetBehavior = "Normal" end
        if value.kind == "Guard" then value.behaviors.GuardBehavior = "Patrol" end
        if value.kind == "Inspector" then value.behaviors.InspectorBehavior = "Waiting" end
        return value
    end
    return api
end
