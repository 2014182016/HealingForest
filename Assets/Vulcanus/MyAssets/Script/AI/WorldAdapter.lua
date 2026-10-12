-- Healing Forest framework foundation.
-- Explicit platform boundary. Missing callbacks fail closed; no guessed Unity APIs.
-- Execution: Server queries or Client presentation. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class WorldAdapter: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type WorldAdapter: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "WorldAdapter"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local api = {}
    function api.CanReach(participantId, targetId, range)
        local fn = dependencies.Adapters.canReach
        if type(fn) ~= "function" then return false, "SERVER_DISTANCE_QUERY_UNCONFIRMED" end
        return fn(participantId, targetId, range)
    end
    function api.CanSee(npcId, subjectId)
        local fn = dependencies.Adapters.canSee
        if type(fn) ~= "function" then return false, "SERVER_VISIBILITY_QUERY_UNCONFIRMED" end
        return fn(npcId, subjectId)
    end
    function api.MoveNpc(npcId, destinationId)
        local fn = dependencies.Adapters.moveNpc
        if type(fn) ~= "function" then return false, "NPC_MOVEMENT_UNCONFIRMED" end
        return fn(npcId, destinationId)
    end
    function api.Present(value)
        local fn = dependencies.Adapters.presentWorld
        if type(fn) ~= "function" then return false, "WORLD_PRESENTATION_UNCONFIRMED" end
        return fn(dependencies.FrameworkSupport.Copy(value))
    end
    return api
end
