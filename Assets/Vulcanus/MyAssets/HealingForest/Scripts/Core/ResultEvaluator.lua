-- Healing Forest framework foundation.
-- Terminal result is immutable. Fatal failures outrank closing success.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class ResultEvaluator: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type ResultEvaluator: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "ResultEvaluator"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local store = dependencies.StateStore
    local clock = dependencies.GameClock
    local api = {}
    function api.Evaluate()
        local state = store.Read()
        if state == nil then return false, "STATE_NOT_INITIALIZED" end
        if state.result ~= nil then return true, state.result end
        if state.phase ~= "Running" then return false, "NOT_RUNNING" end
        local reason = nil
        local outcome = "Failure"
        if state.fatalTargetError then reason = "FATAL_TARGET_ERROR"
        elseif state.suspicion >= 100 then reason = "SUSPICION_LIMIT"
        elseif clock.IsClosed() then
            local required = state.metadata.requiredMissionIds
            local complete = type(required) == "table" and #required > 0
            for _, id in ipairs(required or {}) do
                if state.missions[id] == nil or state.missions[id].state ~= "Closed" then complete = false end
            end
            outcome = complete and "Success" or "Failure"
            reason = complete and "BUSINESS_CLOSED" or "MISSION_INCOMPLETE"
        end
        if reason == nil then return false, "NOT_TERMINAL" end
        local ok, value = store.Commit(state.revision, function(draft)
            draft.result = {
                resultId = draft.sessionId .. ":final", sessionId = draft.sessionId,
                outcome = outcome, reason = reason, completedAt = clock.Now(), metrics = {}
            }
            draft.phase = "Ended"
            draft.stageTime = clock.Now()
            for _, task in pairs(draft.tasks) do
                if task.state == "Running" then task.state = "Cancelled"; task.reason = "SESSION_ENDED" end
            end
            draft.locks = {}
            for _, player in pairs(draft.participants) do player.taskId = nil; player.actionState = "Idle" end
            return true
        end)
        if ok then clock.SetRunning(false); return true, store.Read().result end
        return false, value
    end
    return api
end
