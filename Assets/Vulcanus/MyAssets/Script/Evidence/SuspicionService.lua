-- Healing Forest framework foundation.
-- Applies explicit recognized-event deltas once. Cleanup does not erase earlier suspicion.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class SuspicionService: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type SuspicionService: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "SuspicionService"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local applied = {}
    local api = {}
    function api.Apply(eventId, delta, cause)
        if not dependencies.FrameworkSupport.IsId(eventId) or not dependencies.FrameworkSupport.IsNumber(delta) then return false, "INVALID_SUSPICION_EVENT" end
        if applied[eventId] then return true, "ALREADY_APPLIED" end
        local ok, reason = dependencies.StateStore.Commit(nil, function(state)
            if state.phase ~= "Running" or state.result ~= nil then return false, "SESSION_NOT_ACTIVE" end
            state.suspicion = math.max(0, math.min(100, state.suspicion + delta))
            return true
        end)
        if ok then
            applied[eventId] = true
            dependencies.DomainEventBus.Publish("SUSPICION_CHANGED", {eventId = eventId, delta = delta, cause = cause})
            dependencies.ResultEvaluator.Evaluate()
        end
        return ok, reason
    end
    function api.Decay(delta)
        return false, "DECAY_POLICY_NOT_BOUND"
    end
    return api
end
