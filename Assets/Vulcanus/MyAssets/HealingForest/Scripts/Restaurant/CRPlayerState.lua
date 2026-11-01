-- Camping Restaurant foundation. Server factory; no automatic gameplay.
---@class CRPlayerState: MetaTables
---@type CRPlayerState: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "CRPlayerState"
end

-- Server-private data. Never include this whole record in a public snapshot.
---@param dependencies table
---@return table
function this.Create(dependencies)
    local rules = assert(dependencies.CRDataRules, "CRDataRules required")
    local api = {}
    ---@param userId string
    ---@return table|nil, string|nil
    function api.New(userId)
        if not rules.IsId(userId) then return nil, "INVALID_ID" end
        return {
            schemaVersion = 1, userId = userId, version = 0,
            personalInventory = {}, wallet = 0, cookingMastery = {}, participation = {},
            appliedRewardIds = {}, appliedProgressEventIds = {}, pendingTransfers = {},
            persistenceState = "UnsavedDraft"
        }
    end
    return api
end
