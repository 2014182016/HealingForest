-- Healing Forest framework foundation.
-- AIProfile value factory. Returned records have no engine identity; caller must validate content-specific rules.
-- Execution: Shared configuration. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class AIProfile: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type AIProfile: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "AIProfile"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local support = dependencies.FrameworkSupport
    local api = {}
    function api.Validate(value)
        if type(value) ~= "table" then return false, "RECORD_REQUIRED" end
        if type(value.id) ~= "string" or value.id == "" then return false, "INVALID_ID" end
        if type(value.sightRange) ~= "number" then return false, "INVALID_SIGHTRANGE" end
        if type(value.sightAngle) ~= "number" then return false, "INVALID_SIGHTANGLE" end
        return true
    end
    function api.New(values)
        if type(values) ~= "table" then return nil, "VALUES_REQUIRED" end
        local value = { hearingRange = 0, awarenessGain = 0, awarenessDecay = 0, reactionCooldown = 0 }
        for key, child in pairs(values) do value[key] = support.Copy(child) end
        local valid, reason = api.Validate(value)
        if not valid then return nil, reason end
        return value
    end
    return api
end
