-- Camping Restaurant foundation. Server factory; no automatic gameplay.
---@class CRVisitSessionState: MetaTables
---@type CRVisitSessionState: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "CRVisitSessionState"
end

-- No automatic join, host-to-owner mapping, personal inventory copy, or phase advance.
---@param dependencies table
---@return table
function this.Create(dependencies)
    local rules = assert(dependencies.CRDataRules, "CRDataRules required")
    local api = {}
    ---@param restaurant table Server-loaded restaurant identity
    ---@param sessionId string
    ---@param dayId string
    ---@return table|nil, string|nil
    function api.New(restaurant, sessionId, dayId)
        if type(restaurant) ~= "table" or not rules.IsId(restaurant.restaurantId)
            or not rules.IsId(restaurant.ownerUserId) or not rules.IsId(sessionId)
            or not rules.IsId(dayId) then return nil, "INVALID_ID" end
        return {
            schemaVersion = 1, restaurantId = restaurant.restaurantId,
            ownerUserId = restaurant.ownerUserId, sessionId = sessionId, dayId = dayId,
            stateRevision = 0, phase = "Loading", participants = {},
            sessionBags = {}, communalInventory = {}, provenance = {},
            menuProposals = {}, confirmedMenu = {}, ingredientReservations = {},
            dailyHarvest = {}, works = {}, tasks = {}, locks = {}, foods = {}, orders = {},
            commandResults = {}, cancelledTasks = {}, settlement = {state = "NotStarted"},
            capabilityState = "FoundationOnly"
        }
    end
    return api
end
