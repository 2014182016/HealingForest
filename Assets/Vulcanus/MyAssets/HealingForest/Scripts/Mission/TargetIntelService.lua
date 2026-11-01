-- Healing Forest framework foundation.
-- Observation records are separate from hidden target identity and dangerous execution.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class TargetIntelService: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type TargetIntelService: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "TargetIntelService"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local api = {}
    function api.Observe(participantId, npcId)
        local reachable, reason = dependencies.WorldAdapter.CanReach(participantId, npcId, 1.4)
        if not reachable then return false, reason or "OUT_OF_RANGE" end
        local reveal = dependencies.Adapters.observeClue
        if type(reveal) ~= "function" then return false, "CLUE_CONTENT_POLICY_REQUIRED" end
        local state = dependencies.StateStore.Read()
        if not state or state.phase ~= "Running" or not state.participants[participantId] or not state.npcs[npcId] then return false, "OBSERVATION_INVALID" end
        local clue, why = reveal(participantId, npcId, state)
        if clue == nil then return false, why or "CLUE_UNAVAILABLE" end
        return true, dependencies.FrameworkSupport.Copy(clue)
    end
    return api
end
