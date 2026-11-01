-- Healing Forest framework foundation.
-- General actions are shared; mission preparation/execution are role-specific. Deny unknown actions.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class ActionPolicy: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type ActionPolicy: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "ActionPolicy"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    ---@type table<string, boolean>
    local shared = { Pickup = true, Drop = true, Transfer = true, Cook = true, Serve = true,
        Wash = true, Cleanup = true, Observe = true, Ping = true, CancelTask = true }
    local api = {}
    function api.Check(state, participantId, command)
        local player = state.participants[participantId]
        if not player or not player.connected then return false, "UNKNOWN_OR_DISCONNECTED_PLAYER" end
        if state.phase ~= "Running" or state.result ~= nil then return false, "SESSION_NOT_ACTIVE" end
        local action = command.action
        if not shared[action] and action ~= "PrepareMission" and action ~= "ExecuteMission" then return false, "UNKNOWN_ACTION" end
        if action == "PrepareMission" and player.role ~= "P1" then return false, "P1_PREPARATION_ONLY" end
        if action == "ExecuteMission" and player.role ~= "P2" then return false, "P2_EXECUTION_ONLY" end
        if player.taskId ~= nil and action ~= "CancelTask" and action ~= "Ping" then return false, "PLAYER_BUSY" end
        local function hasVersion(collection, id)
            if id == nil or type(command.expectedVersions) ~= "table" then return false end
            for _, reference in ipairs(command.expectedVersions) do
                if type(reference) == "table" and reference.collection == collection and reference.id == id and reference.version ~= nil then return true end
            end
            return false
        end
        if action == "Transfer" or action == "Serve" or action == "ExecuteMission" then
            if not hasVersion("items", command.itemId) then return false, "ITEM_VERSION_REQUIRED" end
        end
        if action == "Serve" and not hasVersion("orders", command.orderId) then return false, "ORDER_VERSION_REQUIRED" end
        if action == "Cleanup" and not hasVersion("evidence", command.targetId) then return false, "EVIDENCE_VERSION_REQUIRED" end
        if action == "ExecuteMission" and not hasVersion("missions", command.missionId) then return false, "MISSION_VERSION_REQUIRED" end
        if action == "ExecuteMission" then
            local npc = state.npcs[command.targetId]
            if not npc or (npc.kind ~= "Customer" and npc.kind ~= "Target") then return false, "TARGET_NOT_EXECUTABLE" end
            local confirm = dependencies.Adapters.validateDangerConfirmation
            if type(confirm) ~= "function" then return false, "DANGER_CONFIRMATION_UNCONFIRMED" end
            local valid, reason = confirm(participantId, command, state)
            if not valid then return false, reason end
        end
        return true
    end
    return api
end
