-- Healing Forest framework foundation.
-- Recipe-specific task rules must define consumption and cancellation before registration.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class CookingService: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type CookingService: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "CookingService"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local registered = {}
    local api = {}
    function api.RegisterRecipe(recipe, rule)
        if type(recipe) ~= "table" or type(recipe.id) ~= "string" or recipe.consumptionPolicy == nil
            or recipe.cancellationPolicy == nil then return false, "RECIPE_POLICY_REQUIRED" end
        if registered[recipe.id] then return false, "RECIPE_ALREADY_REGISTERED" end
        local ok, reason = dependencies.ActionTaskService.Register("Cook:" .. recipe.id, rule)
        if ok then registered[recipe.id] = dependencies.FrameworkSupport.Copy(recipe) end
        return ok, reason
    end
    function api.Start(participantId, command, recipeId, stationId, duration, prepare)
        if registered[recipeId] == nil then return false, "RECIPE_RULE_NOT_REGISTERED" end
        if type(command) ~= "table" or not dependencies.FrameworkSupport.IsId(command.itemId) then return false, "ITEM_REQUIRED" end
        return dependencies.ActionTaskService.Start(participantId, command, {
            kind = "Cook:" .. recipeId, recipeId = recipeId, stationId = stationId,
            duration = duration, resources = {"station:" .. stationId, "item:" .. command.itemId}, itemId = command.itemId,
            progressCollection = "items", progressId = command.itemId
        }, prepare)
    end
    return api
end
