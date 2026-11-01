-- Healing Forest framework foundation.
-- Normal service only; mission food is explicitly excluded.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class ServingService: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type ServingService: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "ServingService"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local store = dependencies.StateStore
    local api = {}
    function api.Serve(participantId, itemId, orderId, expectedItemVersion, expectedOrderVersion)
        local snapshot = store.Read()
        local order = snapshot and snapshot.orders[orderId]
        if not order then return false, "ORDER_MISSING" end
        -- Callers may widen the serving reach to match their own interaction range.
        local reachable, why = dependencies.WorldAdapter.CanReach(participantId, order.tableId, dependencies.ServeRange or 1.4)
        if not reachable then return false, why or "OUT_OF_RANGE" end
        return store.Commit(nil, function(state)
            if state.phase ~= "Running" or not dependencies.GameClock.IsActionTime() then return false, "SESSION_NOT_ACTIVE" end
            local item, current, player = state.items[itemId], state.orders[orderId], state.participants[participantId]
            if not item or not current or not player or player.taskId then return false, "INVALID_SERVICE" end
            if item.missionId ~= nil then return false, "MISSION_REQUIRES_EXPLICIT_EXECUTION" end
            if item.version ~= expectedItemVersion or current.version ~= expectedOrderVersion then return false, "RESOURCE_VERSION_CONFLICT" end
            if item.ownerId ~= participantId or current.state ~= "Active" or dependencies.GameClock.Now() >= current.deadline then return false, "SERVICE_NOT_AVAILABLE" end
            if item.recipeId ~= current.recipeId or item.quality ~= "Ready" then return false, "WRONG_OR_UNREADY_FOOD" end
            if state.locks["item:" .. itemId] then return false, "RESOURCE_BUSY" end
            local slot = item.slot
            if slot == nil or player.slots[slot] ~= itemId then return false, "SLOT_CONFLICT" end
            player.slots[slot] = nil; store.Bump(player)
            item.ownerId = nil; item.slot = nil; item.location = "Consumed"; store.Bump(item)
            current.state = "Served"; current.servedAt = dependencies.GameClock.Now(); store.Bump(current)
            if dependencies.CompleteServiceMission then
                local awarded, why = dependencies.CompleteServiceMission(state,item,current)
                if not awarded then return false, why end
            end
            return true
        end)
    end
    return api
end
