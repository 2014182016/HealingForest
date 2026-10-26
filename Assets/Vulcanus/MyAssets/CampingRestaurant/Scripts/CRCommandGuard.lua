-- Camping Restaurant foundation. Server factory; no automatic gameplay.
---@class CRCommandGuard: MetaTables
---@type CRCommandGuard: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "CRCommandGuard"
end

-- Envelope validation is not authorization or deduplication.
-- Transport must create actor from callerPlayer, bind session, then validate resource versions.
---@param dependencies table
---@return table
function this.Create(dependencies)
    local rules = assert(dependencies.CRDataRules, "CRDataRules required")
    local api = {}
    ---@param session table
    ---@param actor table Authenticated server-local context
    ---@param command table Untrusted client payload
    ---@return boolean, string
    function api.ValidateEnvelope(session, actor, command)
        if type(session) ~= "table" or type(actor) ~= "table" or type(command) ~= "table"
            or not rules.IsId(session.restaurantId) or not rules.IsId(session.sessionId)
            or not rules.IsId(session.dayId) or not rules.IsId(actor.userId)
            or not rules.IsId(actor.participantId) or not rules.IsId(command.commandId)
            or not rules.IsId(command.action) or not rules.IsCount(command.commandEpoch)
            or type(command.expectedVersions) ~= "table" then return false, "INVALID_ENVELOPE" end
        if command.restaurantId ~= session.restaurantId or command.sessionId ~= session.sessionId
            or command.dayId ~= session.dayId then return false, "STALE_CONTEXT" end
        local member = type(session.participants) == "table" and session.participants[actor.participantId]
        if type(member) ~= "table" or member.userId ~= actor.userId or member.connected ~= true then
            return false, "NOT_PARTICIPANT"
        end
        if command.commandEpoch ~= member.commandEpoch then return false, "STALE_EPOCH" end
        if (command.userId ~= nil and command.userId ~= actor.userId)
            or (command.participantId ~= nil and command.participantId ~= actor.participantId) then
            return false, "ACTOR_MISMATCH"
        end
        -- Length prefixes prevent delimiter collisions. No client actor/owner fields enter this key.
        local parts = {session.sessionId, actor.participantId, tostring(command.commandEpoch), command.commandId}
        for index, value in ipairs(parts) do parts[index] = tostring(#value) .. ":" .. value end
        return true, table.concat(parts, "|")
    end
    return api
end
