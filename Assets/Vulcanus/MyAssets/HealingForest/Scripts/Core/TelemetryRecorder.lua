-- Healing Forest framework foundation.
-- Bounded in-memory telemetry. Export is an injected adapter, not Editor Log persistence.
-- Execution: Local Server or Client. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class TelemetryRecorder: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type TelemetryRecorder: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "TelemetryRecorder"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local support = dependencies.FrameworkSupport
    local rows = {}
    local capacity = 256
    local dropped = 0
    local api = {}
    function api.Record(eventName, fields)
        if not support.IsId(eventName) or type(fields) ~= "table" then return false, "INVALID_EVENT" end
        if fields.token ~= nil or fields.authToken ~= nil then return false, "SENSITIVE_FIELD" end
        if #rows >= capacity then table.remove(rows, 1); dropped = dropped + 1 end
        rows[#rows + 1] = { name = eventName, fields = support.Copy(fields) }
        return true
    end
    function api.Read() return support.Copy(rows), dropped end
    function api.Export()
        local adapter = dependencies.Adapters.telemetryExport
        if type(adapter) ~= "function" then return false, "TELEMETRY_EXPORT_UNCONFIRMED" end
        return adapter(api.Read())
    end
    return api
end
