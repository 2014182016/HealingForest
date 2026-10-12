-- Healing Forest framework foundation.
-- Logical shared pause. Platform authority retention and authenticated reconnection remain adapter gates.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class SessionRecovery: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type SessionRecovery: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "SessionRecovery"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local store = dependencies.StateStore
    local clock = dependencies.GameClock
    local support = dependencies.FrameworkSupport
    local api = {}
    function api.Abort(reason)
        local state = store.Read()
        if state == nil then return false, "STATE_NOT_INITIALIZED" end
        if state.result ~= nil then return true, "RESULT_ALREADY_FINAL" end
        local ok, value = store.Commit(state.revision, function(draft)
            draft.phase = "Aborted"
            draft.result = { resultId = draft.sessionId .. ":final", sessionId = draft.sessionId,
                outcome = "TechnicalAbort", reason = reason, completedAt = clock.Now(), metrics = {} }
            for _, task in pairs(draft.tasks) do
                if task.state == "Running" then task.state = "Cancelled"; task.reason = "TECHNICAL_ABORT" end
            end
            draft.locks = {}
            for _, player in pairs(draft.participants) do player.taskId = nil; player.actionState = "Idle" end
            return true
        end)
        if ok then clock.SetRunning(false) end
        return ok, value
    end
    function api.Suspend()
        if dependencies.Adapters.authorityRetained ~= true then return api.Abort("AUTHORITY_RETENTION_UNCONFIRMED") end
        local ok, reason = store.Commit(nil, function(state)
            if state.phase ~= "Running" then return false, "INVALID_PHASE" end
            state.phase = "Suspended"
            for _, player in pairs(state.participants) do player.epoch = player.epoch + 1; player.ready = false end
            return true
        end)
        if ok then clock.SetRunning(false) end
        return ok, reason
    end
    function api.AccumulatePause(realDelta)
        if not support.IsNumber(realDelta) or realDelta < 0 then return false, "INVALID_DELTA" end
        local ok, reason = store.Commit(nil, function(state)
            if state.phase ~= "Suspended" then return false, "NOT_SUSPENDED" end
            state.pauseTotal = state.pauseTotal + realDelta
            return true
        end)
        if ok and store.Read().pauseTotal >= 60 then return api.Abort("PAUSE_BUDGET_EXCEEDED") end
        return ok, reason
    end
    function api.Resume()
        -- This adapter must prove authenticated original users, complete snapshots,
        -- both ready and the 3 second resume countdown; a local boolean is insufficient.
        local verify = dependencies.Adapters.verifyResume
        if type(verify) ~= "function" then return false, "RESUME_ADAPTER_UNCONFIRMED" end
        local snapshot = store.Read()
        if not snapshot or snapshot.phase ~= "Suspended" then return false, "NOT_SUSPENDED" end
        local valid, why = verify(support.Copy(snapshot))
        if not valid then return false, why end
        local ok, reason = store.Commit(snapshot.revision, function(state)
            if state.pauseTotal >= 60 then return false, "PAUSE_BUDGET_EXCEEDED" end
            for _, task in pairs(state.tasks) do
                if task.state == "Running" then task.state = "Cancelled"; task.reason = "RESUMED_WITH_NEW_INPUT" end
            end
            state.locks = {}
            for _, player in pairs(state.participants) do player.epoch = player.epoch + 1; player.taskId = nil; player.actionState = "Idle" end
            for _, mission in pairs(state.missions) do
                if mission.state == "Sync" then mission.state = "Prepare" end
            end
            state.phase = "Running"
            return true
        end)
        if ok then clock.SetRunning(true) end
        return ok, reason
    end
    return api
end
