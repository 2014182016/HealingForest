-- Healing Forest framework foundation.
-- Drives effective time and dispatches work deadlines before the closing boundary.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class StageDirector: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type StageDirector: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "StageDirector"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local api = {}
    function api.Configure(stage)
        if type(stage) ~= "table" or stage.duration ~= 300 or type(stage.requiredMissionIds) ~= "table" or #stage.requiredMissionIds == 0 then return false, "STAGE01_CONFIGURATION_REQUIRED" end
        local state = dependencies.StateStore.Read()
        if not state or state.phase ~= "Lobby" then return false, "NOT_IN_LOBBY" end
        local ok, reason = dependencies.GameClock.Configure(stage.duration)
        if not ok then return false, reason end
        return dependencies.StateStore.Commit(state.revision, function(draft)
            draft.metadata.stageId = stage.id
            draft.metadata.requiredMissionIds = dependencies.FrameworkSupport.Copy(stage.requiredMissionIds)
            return true
        end)
    end
    function api.Tick(deltaTime)
        local support, clock, store = dependencies.FrameworkSupport, dependencies.GameClock, dependencies.StateStore
        if not support.IsNumber(deltaTime) or deltaTime < 0 then return false, "INVALID_DELTA" end
        local state = store.Read()
        if not state or state.phase ~= "Running" then return false, "SESSION_NOT_ACTIVE" end
        local endTime = math.min(clock.Duration(), clock.Now() + deltaTime)
        local deadlines = {}
        for _, task in pairs(state.tasks) do
            if task.state == "Running" and task.finishAt > clock.Now() and task.finishAt < endTime then deadlines[#deadlines + 1] = task.finishAt end
        end
        table.sort(deadlines)
        for _, deadline in ipairs(deadlines) do
            if deadline > clock.Now() then clock.Advance(deadline - clock.Now()) end
            dependencies.ActionTaskService.Tick()
            dependencies.MissionDirector.RefreshCleanup()
            dependencies.ResultEvaluator.Evaluate()
            if store.Read().phase ~= "Running" then return true end
        end
        clock.Advance(endTime - clock.Now())
        if clock.IsActionTime() then
            dependencies.ActionTaskService.Tick()
            dependencies.MissionDirector.RefreshCleanup()
        end
        store.Commit(nil, function(draft) draft.stageTime = clock.Now(); return true end)
        dependencies.ResultEvaluator.Evaluate()
        if store.Read().phase == "Running" then
            dependencies.OrderScheduler.Expire()
            -- Scheduling is explicitly enabled only when the content factory is installed.
            if dependencies.Adapters.buildScheduledOrder then dependencies.OrderScheduler.Tick() end
        end
        return true
    end
    return api
end
