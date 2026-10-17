-- Healing Forest framework foundation.
-- Explicit time tasks, owner locks and cancellation tombstones. Mutators must be synchronous and side-effect-free.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class ActionTaskService: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type ActionTaskService: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "ActionTaskService"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local store = dependencies.StateStore
    local clock = dependencies.GameClock
    local support = dependencies.FrameworkSupport
    ---@type table<string, {validate: function, complete: function}>
    local rules = {}
    local cancelled = {}
    local api = {}
    local function release(state, task)
        for _, resourceId in ipairs(task.resources) do
            if state.locks[resourceId] == task.id then state.locks[resourceId] = nil end
        end
        local player = state.participants[task.participantId]
        if player and player.taskId == task.id then player.taskId = nil; player.actionState = "Idle"; store.Bump(player) end
    end
    -- Progress belongs to the work object, not a player, station or cancelled task.
    ---@param state table
    ---@param task table
    ---@return table|nil
    local function progressObject(state, task)
        local collection = task.progressCollection
        if collection ~= "items" and collection ~= "evidence" then return nil end
        local object = state[collection][task.progressId]
        if not object or object.cleared or object.location == "Consumed" or object.location == "Discarded" then return nil end
        return object
    end
    ---@param state table
    ---@param task table
    local function rememberProgress(state, task)
        local object = progressObject(state, task)
        if not object or object.quality ~= task.progressQuality or object.attemptId ~= task.progressAttemptId then return end
        for _, resourceId in ipairs(task.resources) do
            if state.locks[resourceId] ~= task.id then return end
        end
        for id, token in pairs(task.progressFingerprint or {}) do
            local member = state.items[id]
            if not member or member.token ~= token or member.version ~= task.inputVersions[id] then return end
        end
        local elapsed = math.max(0, math.min(task.duration, task.duration - math.max(0, task.finishAt - clock.Now())))
        object.actionProgress = object.actionProgress or {}
        object.actionProgress[task.kind] = {elapsed = elapsed, duration = task.duration,
            quality = task.progressQuality, attemptId = task.progressAttemptId,
            fingerprint = support.Copy(task.progressFingerprint)}
        store.Bump(object)
    end
    -- Called only inside a StateStore commit, including shared-pause recovery.
    ---@param state table
    ---@param task table
    ---@param reason string
    function api.CancelInState(state, task, reason)
        if task.state ~= "Running" then return end
        rememberProgress(state, task)
        task.state = "Cancelled"; task.reason = reason
        state.stageTime = clock.Now()
        release(state, task)
    end
    function api.MakeId(participantId, epoch, commandId)
        return string.format("%d:%s:%.0f:%.0f", #participantId, participantId, epoch, commandId)
    end
    function api.Register(kind, rule)
        if rules[kind] or type(rule) ~= "table" or type(rule.validate) ~= "function" or type(rule.complete) ~= "function" then
            return false, "INVALID_TASK_RULE"
        end
        rules[kind] = rule
        return true
    end
    -- prepare mutates only the draft: placement and task start commit or roll back together.
    function api.Start(participantId, command, specification, prepare)
        local taskId = api.MakeId(participantId, command.epoch, command.commandId)
        if cancelled[taskId] then return false, "CANCELLED_BEFORE_START" end
        if type(specification) ~= "table" or not support.IsNumber(specification.duration)
            or specification.duration <= 0 or type(specification.resources) ~= "table" then return false, "INVALID_TASK" end
        local rule = rules[specification.kind]
        if rule == nil then return false, "TASK_RULE_NOT_REGISTERED" end
        local ok, reason = store.Commit(nil, function(state)
            local player = state.participants[participantId]
            if state.phase ~= "Running" or not clock.IsActionTime() or not player or player.epoch ~= command.epoch then return false, "SESSION_OR_EPOCH_INVALID" end
            if player.taskId ~= nil or state.tasks[taskId] ~= nil then return false, "TASK_ALREADY_ACTIVE" end
            for _, resourceId in ipairs(specification.resources) do
                if state.locks[resourceId] ~= nil then return false, "RESOURCE_BUSY" end
            end
            if prepare ~= nil then
                if type(prepare) ~= "function" then return false, "INVALID_TASK_PREPARATION" end
                local prepared, why = prepare(state)
                if not prepared then return false, why end
            end
            local task = support.Copy(specification)
            task.id = taskId; task.participantId = participantId; task.epoch = command.epoch
            task.startedAt = clock.Now(); task.finishAt = task.startedAt + task.duration; task.state = "Running"
            local valid, why = rule.validate(state, task)
            if not valid then return false, why end
            local object = progressObject(state, task)
            if task.progressCollection and not object then return false, "PROGRESS_OBJECT_UNAVAILABLE" end
            task.resumedElapsed = 0
            if object then
                task.progressQuality = object.quality; task.progressAttemptId = object.attemptId
                local saved = object.actionProgress and object.actionProgress[task.kind]
                if saved and saved.quality == object.quality and saved.attemptId == object.attemptId
                    and saved.duration == task.duration and support.IsNumber(saved.elapsed)
                    and support.Equal(saved.fingerprint, task.progressFingerprint) then
                    task.resumedElapsed = math.max(0, math.min(task.duration, saved.elapsed))
                end
            end
            task.finishAt = task.startedAt + task.duration - task.resumedElapsed
            state.stageTime = clock.Now()
            state.tasks[taskId] = task
            for _, resourceId in ipairs(task.resources) do state.locks[resourceId] = taskId end
            -- Automatic equipment keeps its resource locks while freeing the operator for other work.
            if not task.automatic then player.taskId = taskId; player.actionState = specification.kind; store.Bump(player) end
            return true
        end)
        return ok, ok and taskId or reason
    end
    function api.Cancel(participantId, epoch, taskId)
        local snapshot = store.Read()
        local player = snapshot and snapshot.participants[participantId]
        if not player or player.epoch ~= epoch then return false, "STALE_EPOCH" end
        -- Caller may cancel an unacknowledged start only in their own task namespace.
        local prefix = string.format("%d:%s:%.0f:", #participantId, participantId, epoch)
        if type(taskId) ~= "string" or string.sub(taskId, 1, #prefix) ~= prefix then return false, "NOT_TASK_OWNER" end
        local task = snapshot.tasks[taskId]
        if task == nil then cancelled[taskId] = true; return true, "CANCELLED_BEFORE_START" end
        if task.state ~= "Running" then return true, task.state end
        return store.Commit(snapshot.revision, function(state)
            local current = state.tasks[taskId]
            api.CancelInState(state, current, "USER_CANCELLED")
            return true
        end)
    end
    function api.Tick()
        if not clock.IsActionTime() then return false, "SESSION_NOT_ACTIVE" end
        local snapshot = store.Read()
        if not snapshot or snapshot.phase ~= "Running" then return false, "SESSION_NOT_ACTIVE" end
        for id, oldTask in pairs(snapshot.tasks) do
            if oldTask.state == "Running" then
                local ok, reason = store.Commit(nil, function(state)
                    local task = state.tasks[id]
                    local player = state.participants[task.participantId]
                    local rule = rules[task.kind]
                    local valid = player ~= nil and player.epoch == task.epoch and rule ~= nil
                    local why = "TASK_CONTEXT_LOST"
                    if valid and rule ~= nil then valid, why = rule.validate(state, task) end
                    for _, resourceId in ipairs(task.resources) do
                        if state.locks[resourceId] ~= task.id then valid = false; why = "LOCK_LOST" end
                    end
                    if not valid then
                        api.CancelInState(state, task, why); return true
                    end
                    if rule == nil then return false, "TASK_RULE_LOST" end
                    if clock.Now() < task.finishAt then return false, "NO_CHANGE" end
                    local completed, completeReason = rule.complete(state, task)
                    if completed ~= true then return false, completeReason or "COMPLETION_REJECTED" end
                    -- Completion may transform/consume the object, so use its identity directly.
                    local collection = task.progressCollection and state[task.progressCollection]
                    local object = collection and collection[task.progressId]
                    if object and object.actionProgress then
                        object.actionProgress[task.kind] = nil
                        if next(object.actionProgress) == nil then object.actionProgress = nil end
                        store.Bump(object)
                    end
                    task.state = "Completed"; release(state, task)
                    return true
                end)
                if not ok and reason ~= "NO_CHANGE" then
                    api.Cancel(oldTask.participantId, oldTask.epoch, id)
                end
            end
        end
        return true
    end
    return api
end
