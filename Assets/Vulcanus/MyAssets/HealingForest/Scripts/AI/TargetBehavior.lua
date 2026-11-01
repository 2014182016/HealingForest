-- Healing Forest framework foundation.
-- Target state-transition foundation; navigation, timers and autonomous decisions are not bound.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class TargetBehavior: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type TargetBehavior: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "TargetBehavior"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local transitions = { Normal = { Observing = true, Alert = true }, Observing = { Normal = true, Alert = true }, Alert = { Moving = true, Leaving = true }, Moving = { Normal = true, Leaving = true }, Leaving = { Exited = true } }
    local api = {}
    function api.CanTransition(current, nextState)
        return transitions[current] ~= nil and transitions[current][nextState] == true
    end
    function api.Transition(npcId, nextState)
        return dependencies.StateStore.Commit(nil, function(state)
            if state.phase ~= "Running" then return false, "SESSION_NOT_ACTIVE" end
            local npc = state.npcs[npcId]
            if not npc then return false, "NPC_MISSING" end
            local current = npc.behaviors and npc.behaviors["TargetBehavior"]
            if not api.CanTransition(current, nextState) then return false, "INVALID_NPC_TRANSITION" end
            npc.behaviors["TargetBehavior"] = nextState
            dependencies.StateStore.Bump(npc)
            return true
        end)
    end
    return api
end
