-- Healing Forest framework foundation.
-- Five non-authoritative signals. Transport must preserve recipient visibility rules.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class PingService: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type PingService: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "PingService"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local last = {}
    local allowed = { Ready = true, Execute = true, Help = true, Warning = true, Cleanup = true }
    local api = {}
    function api.Send(participantId, kind, targetId)
        local state = dependencies.StateStore.Read()
        local now = dependencies.GameClock.Now()
        if not state or state.phase ~= "Running" or not state.participants[participantId] or not allowed[kind] then return false, "INVALID_PING" end
        if last[participantId] and now - last[participantId] < 1 then return false, "PING_COOLDOWN" end
        local send = dependencies.Adapters.sendPing
        if type(send) ~= "function" then return false, "PING_TRANSPORT_UNCONFIRMED" end
        local ok, reason = send(participantId, kind, targetId)
        if ok then last[participantId] = now end
        return ok, reason
    end
    return api
end
