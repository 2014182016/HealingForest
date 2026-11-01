-- Healing Forest framework foundation.
-- C3 extension remains gated until timing, compensation and retry policy are approved.
-- Execution: Server extension. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class SyncMissionRule: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type SyncMissionRule: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "SyncMissionRule"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local api = {}
    function api.CheckPreparation(context)
        if context.mission == nil or context.mission.cooperation ~= "C3" then return false, "NOT_C3" end
        return false, "C3_CONTENT_POLICY_NOT_CONFIGURED"
    end
    function api.CheckExecution(context) return false, "C3_TIMING_NOT_VERIFIED" end
    function api.BuildOutcome(context) return nil, "C3_OUTCOME_NOT_CONFIGURED" end
    function api.ResolveFailure(reason) return "Prepare", "C3_RETRY_POLICY_REQUIRED" end
    return api
end
