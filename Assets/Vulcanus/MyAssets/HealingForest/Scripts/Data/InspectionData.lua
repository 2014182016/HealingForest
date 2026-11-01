-- Healing Forest framework foundation.
-- InspectionData value factory. Returned records have no engine identity; caller must validate content-specific rules.
-- Execution: Shared configuration. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class InspectionData: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type InspectionData: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "InspectionData"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local support = dependencies.FrameworkSupport
    local api = {}
    function api.Validate(value)
        if type(value) ~= "table" then return false, "RECORD_REQUIRED" end
        if type(value.id) ~= "string" or value.id == "" then return false, "INVALID_ID" end
        return true
    end
    function api.New(values)
        if type(values) ~= "table" then return nil, "VALUES_REQUIRED" end
        local value = { threshold = 70, probabilityPerMinute = 0.10, cooldown = 90, maxVisits = 1, warningSeconds = 3, accuracy = 0.70, routeSet = {}, zoneStaySeconds = 5 }
        for key, child in pairs(values) do value[key] = support.Copy(child) end
        local valid, reason = api.Validate(value)
        if not valid then return nil, reason end
        return value
    end
    return api
end
