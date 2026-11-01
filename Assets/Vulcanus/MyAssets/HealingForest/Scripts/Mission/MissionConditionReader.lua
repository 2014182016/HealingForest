-- Healing Forest framework foundation.
-- Detached read-only condition projection for mission rules.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class MissionConditionReader: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type MissionConditionReader: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "MissionConditionReader"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local api = {}
    function api.Read(participantId, missionId, itemId, targetId)
        local state = dependencies.StateStore.Read()
        if not state then return nil, "STATE_NOT_INITIALIZED" end
        local item = state.items[itemId]
        return { preparer = item and state.participants[item.preparedBy], phase = state.phase, now = dependencies.GameClock.Now(),
            participant = state.participants[participantId], mission = state.missions[missionId],
            item = state.items[itemId], target = state.npcs[targetId] }
    end
    return api
end
