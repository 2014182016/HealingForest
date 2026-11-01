-- Camping Restaurant foundation. Server factory; no automatic gameplay.
---@class CRActionPolicy: MetaTables
---@type CRActionPolicy: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "CRActionPolicy"
end

-- Permission gate only. Distance, phase, versions, locks and resources still require validation.
---@param dependencies table
---@return table
function this.Create(dependencies)
    local rules = assert(dependencies.CRDataRules, "CRDataRules required")
    local ownerOnly = {ChangeLayout=true, BuyFacility=true, ConfirmMenu=true, OpenBusiness=true, RequestDayReturn=true}
    local cooperative = {Farm=true, Cook=true, Serve=true, DepositSession=true, DonatePersonal=true,
        ProposeMenu=true, SetReady=true, ReturnHome=true, CancelTask=true}
    local api = {}
    ---@param restaurant table
    ---@param session table
    ---@param actor table Server-authenticated context, never the client payload
    ---@param action string
    ---@return boolean, string
    function api.HasPermission(restaurant, session, actor, action)
        if type(restaurant) ~= "table" or type(session) ~= "table" or type(actor) ~= "table"
            or not rules.IsId(actor.userId) or not rules.IsId(actor.participantId)
            or not rules.IsId(restaurant.restaurantId) or not rules.IsId(restaurant.ownerUserId) then
            return false, "INVALID_CONTEXT"
        end
        if session.restaurantId ~= restaurant.restaurantId or session.ownerUserId ~= restaurant.ownerUserId then
            return false, "RESTAURANT_MISMATCH"
        end
        local member = type(session.participants) == "table" and session.participants[actor.participantId]
        if type(member) ~= "table" or member.userId ~= actor.userId or member.connected ~= true then
            return false, "NOT_PARTICIPANT"
        end
        if ownerOnly[action] then
            if actor.userId ~= restaurant.ownerUserId then return false, "OWNER_ONLY" end
            return true, "PERMISSION_ONLY"
        end
        if cooperative[action] then return true, "PERMISSION_ONLY" end
        return false, "ACTION_NOT_SUPPORTED"
    end
    return api
end
