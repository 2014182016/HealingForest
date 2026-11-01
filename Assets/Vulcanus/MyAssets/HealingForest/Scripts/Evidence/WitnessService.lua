-- Healing Forest framework foundation.
-- Deduplicates recognized NPC/event pairs for the session; stores facts after successful visibility checks.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class WitnessService: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type WitnessService: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "WitnessService"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local recognized = {}
    local api = {}
    function api.Recognize(npcId, eventId, evidenceId, severity)
        if not dependencies.FrameworkSupport.IsNumber(severity) or severity < 0 then return false, "INVALID_SEVERITY" end
        local key = #npcId .. ":" .. npcId .. ":" .. eventId
        if recognized[key] then return false, "ALREADY_RECOGNIZED" end
        local state = dependencies.StateStore.Read()
        local evidence = state and state.evidence[evidenceId]
        if not state or state.phase ~= "Running" or not state.npcs[npcId] or not evidence or evidence.cleared or evidence.state ~= "Visible" then return false, "NOT_PERCEIVABLE" end
        local visible, reason = dependencies.WorldAdapter.CanSee(npcId, evidenceId)
        if not visible then return false, reason or "NOT_VISIBLE" end
        recognized[key] = { eventId = key, npcId = npcId, evidenceId = evidenceId, severity = severity, time = dependencies.GameClock.Now() }
        dependencies.DomainEventBus.Publish("WITNESS_EVENT", recognized[key])
        return true
    end
    function api.Read() return dependencies.FrameworkSupport.Copy(recognized) end
    return api
end
