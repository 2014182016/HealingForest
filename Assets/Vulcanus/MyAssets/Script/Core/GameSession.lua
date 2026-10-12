-- Healing Forest framework foundation.
-- Two distinct participants with fixed roles. A new round requires a new registry/session.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class GameSession: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type GameSession: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "GameSession"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local store = dependencies.StateStore
    local clock = dependencies.GameClock
    local support = dependencies.FrameworkSupport
    local api = {}
    function api.Initialize(sessionId) return store.Initialize(sessionId) end
    function api.Join(participantId, role)
        if not support.IsId(participantId) or (role ~= "P1" and role ~= "P2") then return false, "INVALID_PARTICIPANT" end
        return store.Commit(nil, function(state)
            if state.phase ~= "Lobby" then return false, "ROLES_LOCKED" end
            if state.participants[participantId] ~= nil then return false, "ALREADY_JOINED" end
            for _, player in pairs(state.participants) do
                if player.role == role then return false, "ROLE_TAKEN" end
            end
            state.participants[participantId] = {
                id = participantId, role = role, epoch = 1, connected = true, ready = false,
                slots = {}, selectedSlot = 1, actionState = "Idle", taskId = nil, version = 1
            }
            return true
        end)
    end
    function api.SetReady(participantId, ready)
        return store.Commit(nil, function(state)
            if state.phase ~= "Lobby" then return false, "NOT_IN_LOBBY" end
            local player = state.participants[participantId]
            if player == nil then return false, "UNKNOWN_PARTICIPANT" end
            player.ready = ready == true
            store.Bump(player)
            return true
        end)
    end
    function api.Start()
        local ok, result = store.Commit(nil, function(state)
            if state.phase ~= "Lobby" then return false, "INVALID_PHASE" end
            local count = 0
            for _, player in pairs(state.participants) do
                if not player.ready or not player.connected then return false, "PARTICIPANTS_NOT_READY" end
                count = count + 1
            end
            if count ~= 2 then return false, "TWO_PLAYERS_REQUIRED" end
            state.phase = "Running"
            return true
        end)
        if ok then clock.SetRunning(true) end
        return ok, result
    end
    function api.Phase()
        local state = store.Read()
        return state and state.phase or "Uninitialized"
    end
    return api
end
