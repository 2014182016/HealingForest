-- Healing Forest framework foundation.
-- Reward application requires an idempotent durable adapter keyed by resultId.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class ProgressionService: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type ProgressionService: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "ProgressionService"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local applied = {}
    local api = {}
    function api.Apply(result)
        if result == nil or result.resultId == nil then return false, "INVALID_RESULT" end
        if result.outcome ~= "Success" then return false, "NO_SUCCESS_REWARD" end
        if applied[result.resultId] then return true, "ALREADY_APPLIED" end
        local adapter = dependencies.Adapters.applyRewardOnce
        if type(adapter) ~= "function" then return false, "REWARD_POLICY_AND_STORAGE_UNCONFIRMED" end
        local ok, reason = adapter(dependencies.FrameworkSupport.Copy(result))
        if ok then applied[result.resultId] = true end
        return ok, reason
    end
    return api
end
