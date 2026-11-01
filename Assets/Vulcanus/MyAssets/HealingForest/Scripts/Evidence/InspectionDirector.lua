-- Healing Forest framework foundation.
-- Pure inspection eligibility and probability conversion. Spawning and scheduling remain explicit.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class InspectionDirector: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type InspectionDirector: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "InspectionDirector"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local api = {}
    function api.ShouldSchedule(policy, status, suspicion, now, elapsed, sample)
        local support = dependencies.FrameworkSupport
        if not support.IsNumber(elapsed) or elapsed < 0 or not support.IsNumber(sample) or sample < 0 or sample >= 1 then return false, "INVALID_RANDOM_INPUT" end
        if status.visits >= policy.maxVisits then return false, "VISIT_CAP" end
        if status.pending then return false, "ALREADY_PENDING" end
        if status.lastVisit and now - status.lastVisit < policy.cooldown then return false, "COOLDOWN" end
        if suspicion >= 100 then return false, "STAGE_FAILED" end
        if suspicion >= 85 then return true, "FORCED_INSPECTION" end
        if suspicion < policy.threshold then return false, "BELOW_THRESHOLD" end
        local chance = 1 - (1 - policy.probabilityPerMinute) ^ (elapsed / 60)
        return sample < chance, "PROBABILITY_CHECK"
    end
    function api.Schedule()
        return false, "INSPECTION_SPAWN_AND_WARNING_BINDING_REQUIRED"
    end
    return api
end
