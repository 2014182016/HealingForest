-- Camping Restaurant foundation. Server factory; no automatic gameplay.
---@class CRWorkState: MetaTables
---@type CRWorkState: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "CRWorkState"
end

-- Work survives input release. taskId belongs to one attempt, workId to the food process.
---@param dependencies table
---@return table
function this.Create(dependencies)
    local rules = assert(dependencies.CRDataRules, "CRDataRules required")
    local api = {}
    ---@param workId string
    ---@param recipeId string
    ---@param stationId string
    ---@return table|nil, string|nil
    function api.New(workId, recipeId, stationId)
        if not rules.IsId(workId) or not rules.IsId(recipeId) or not rules.IsId(stationId) then
            return nil, "INVALID_ID"
        end
        return {
            workId = workId, recipeId = recipeId, stationId = stationId, version = 0,
            state = "Draft", attempt = {}, consumedIngredients = {}, completedSteps = {},
            inputProgress = {}, mistakes = {}, heat = {}, quality = {},
            remainingPortions = 0, finalRetrievalConfirmed = false
        }
    end
    return api
end
