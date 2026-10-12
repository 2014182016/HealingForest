-- Healing Forest framework foundation.
-- Customer or Target state-transition foundation; navigation, timers and autonomous decisions are not bound.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class CustomerBehavior: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type CustomerBehavior: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "CustomerBehavior"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local transitions = { Entering = { Seated = true }, Seated = { Ordering = true }, Ordering = { Waiting = true }, Waiting = { Eating = true, Leaving = true }, Eating = { Leaving = true }, Leaving = { Exited = true } }
    local api = {}
    function api.CanTransition(current, nextState)
        return transitions[current] ~= nil and transitions[current][nextState] == true
    end
    function api.Transition(npcId, nextState)
        return dependencies.StateStore.Commit(nil, function(state)
            if state.phase ~= "Running" then return false, "SESSION_NOT_ACTIVE" end
            local npc = state.npcs[npcId]
            if not npc then return false, "NPC_MISSING" end
            local current = npc.behaviors and npc.behaviors["CustomerBehavior"]
            if not api.CanTransition(current, nextState) then return false, "INVALID_NPC_TRANSITION" end
            npc.behaviors["CustomerBehavior"] = nextState
            dependencies.StateStore.Bump(npc)
            return true
        end)
    end
    return api
end
