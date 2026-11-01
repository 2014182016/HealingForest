-- Camping Restaurant foundation. Server factory; no automatic gameplay.
---@class CRRestaurantState: MetaTables
---@type CRRestaurantState: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "CRRestaurantState"
end

-- Server data model. This draft is not a loaded/saved restaurant.
---@param dependencies table
---@return table
function this.Create(dependencies)
    local rules = assert(dependencies.CRDataRules, "CRDataRules required")
    local api = {}
    ---@param restaurantId string
    ---@param ownerUserId string
    ---@return table|nil, string|nil
    function api.New(restaurantId, ownerUserId)
        if not rules.IsId(restaurantId) or not rules.IsId(ownerUserId) then return nil, "INVALID_ID" end
        return {
            schemaVersion = 1, restaurantId = restaurantId, ownerUserId = ownerUserId,
            version = 0, dayIndex = 0, layout = {}, facilities = {}, decorations = {},
            inventory = {}, salesBalance = 0, customerAffinity = {},
            appliedServiceIds = {}, decorationRewardIds = {}, pendingTransfers = {},
            persistenceState = "UnsavedDraft"
        }
    end
    return api
end
