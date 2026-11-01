-- Healing Forest framework foundation.
-- Atomic transfer of one logical item and both participant slots.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class InventoryService: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type InventoryService: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "InventoryService"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local store = dependencies.StateStore
    local api = {}
    function api.Transfer(fromId, toId, itemId, expectedVersion)
        if fromId == toId then return false, "SAME_PARTICIPANT" end
        local reachable, why = dependencies.WorldAdapter.CanReach(fromId, toId, 0.6)
        if not reachable then return false, why or "OUT_OF_RANGE" end
        return store.Commit(nil, function(state)
            if state.phase ~= "Running" or not dependencies.GameClock.IsActionTime() then return false, "SESSION_NOT_ACTIVE" end
            local sender, receiver, item = state.participants[fromId], state.participants[toId], state.items[itemId]
            if not sender or not receiver or not item then return false, "INVALID_TRANSFER_TARGET" end
            if not sender.connected or not receiver.connected then return false, "PLAYER_DISCONNECTED" end
            if sender.taskId or receiver.taskId or state.locks["item:" .. itemId] then return false, "RESOURCE_BUSY" end
            if item.version ~= expectedVersion or item.ownerId ~= fromId then return false, "OWNERSHIP_OR_VERSION_CONFLICT" end
            local fromSlot, toSlot = nil, nil
            for slot = 1, 2 do
                if sender.slots[slot] == itemId then fromSlot = slot end
                if receiver.slots[slot] == nil and toSlot == nil then toSlot = slot end
            end
            if fromSlot == nil or toSlot == nil then return false, "SLOT_UNAVAILABLE" end
            if item.missionId ~= nil then
                local mission = state.missions[item.missionId]
                if not mission or mission.attemptId ~= item.attemptId or item.preparedBy == nil then return false, "MISSION_ITEM_INVALID" end
                if receiver.role == "P2" then
                    if sender.role ~= "P1" or item.preparedBy ~= fromId then return false, "PREPARATION_LINEAGE_INVALID" end
                    item.handedTo = toId
                    mission.state = "Ready"
                elseif receiver.role == "P1" then
                    item.handedTo = nil
                    mission.state = "Prepare"
                else return false, "ROLE_INVALID" end
                store.Bump(mission)
            end
            sender.slots[fromSlot] = nil; receiver.slots[toSlot] = itemId
            item.ownerId = toId; item.slot = toSlot; item.location = "Carried"
            store.Bump(sender); store.Bump(receiver); store.Bump(item)
            return true
        end)
    end
    function api.Owner(itemId)
        local state = store.Read()
        return state and state.items[itemId] and state.items[itemId].ownerId
    end
    return api
end
