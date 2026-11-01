-- Healing Forest framework foundation.
-- Coordinates C2 execution and cleanup. Outcome changes are committed together.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class MissionDirector: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type MissionDirector: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "MissionDirector"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local store = dependencies.StateStore
    local api = {}
    function api.Execute(participantId, command)
        local state = store.Read()
        if not state then return false, "STATE_NOT_INITIALIZED" end
        local valid, why = dependencies.ActionPolicy.Check(state, participantId, command)
        if not valid or command.action ~= "ExecuteMission" then return false, why or "WRONG_ACTION" end
        valid, why = store.CheckVersions(state, command.expectedVersions)
        if not valid then return false, why end
        valid, why = dependencies.WorldAdapter.CanReach(participantId, command.targetId, 1.4)
        if not valid then return false, why or "OUT_OF_RANGE" end
        local context = dependencies.MissionConditionReader.Read(participantId, command.missionId, command.itemId, command.targetId)
        local outcome, reason = dependencies.FoodMissionRule.BuildOutcome(context)
        if not outcome then return false, reason end
        local ok, result = store.Commit(state.revision, function(draft)
            local item, player, mission = draft.items[command.itemId], draft.participants[participantId], draft.missions[command.missionId]
            if not item or not player or not mission or item.slot == nil or player.slots[item.slot] ~= item.id then return false, "ITEM_CHANGED" end
            if draft.locks["item:" .. item.id] then return false, "RESOURCE_BUSY" end
            if outcome.fatalTargetError then draft.fatalTargetError = true; return true end
            local ids = {}
            for index, definition in ipairs(outcome.evidenceDefinitions) do
                local id = mission.attemptId .. ":evidence:" .. index
                if draft.evidence[id] ~= nil then return false, "EVIDENCE_ID_REUSED" end
                if type(definition.definitionId) ~= "string" or type(definition.cleanSeconds) ~= "number" or definition.cleanSeconds <= 0 then return false, "EVIDENCE_DEFINITION_INVALID" end
                local evidence = dependencies.FrameworkSupport.Copy(definition)
                evidence.id = id; evidence.missionId = mission.id; evidence.cleared = false; evidence.state = "Visible"; evidence.version = 1
                draft.evidence[id] = evidence; ids[#ids + 1] = id
            end
            player.slots[item.slot] = nil; item.ownerId = nil; item.slot = nil; item.location = "Consumed"
            store.Bump(player); store.Bump(item)
            mission.executionSucceeded = true; mission.executedBy = participantId
            mission.evidenceIds = ids; mission.evidenceResolved = true
            mission.state = #ids == 0 and "Closed" or "Cleanup"
            if mission.state == "Closed" then mission.closedAt = dependencies.GameClock.Now() end
            store.Bump(mission)
            return true
        end)
        if ok then dependencies.ResultEvaluator.Evaluate() end
        return ok, result
    end
    function api.RefreshCleanup()
        return store.Commit(nil, function(state)
            if state.phase ~= "Running" then return false, "SESSION_NOT_ACTIVE" end
            local changed = false
            for _, mission in pairs(state.missions) do
                if mission.state == "Cleanup" and mission.executionSucceeded and mission.evidenceResolved then
                    local complete = true
                    for _, id in ipairs(mission.evidenceIds) do
                        if not state.evidence[id] or not state.evidence[id].cleared then complete = false end
                    end
                    if complete then mission.state = "Closed"; mission.closedAt = dependencies.GameClock.Now(); store.Bump(mission); changed = true end
                end
            end
            return changed, "NO_CHANGE"
        end)
    end
    return api
end
