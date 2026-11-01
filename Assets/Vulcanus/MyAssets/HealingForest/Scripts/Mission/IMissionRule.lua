-- Healing Forest framework foundation.
-- Fail-closed interface. Concrete rules override all needed methods.
-- Execution: Server contract. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class IMissionRule: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type IMissionRule: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "IMissionRule"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local api = {}
    function api.CheckPreparation(context) return false, "PREPARATION_RULE_NOT_IMPLEMENTED" end
    function api.CheckExecution(context) return false, "EXECUTION_RULE_NOT_IMPLEMENTED" end
    function api.BuildOutcome(context) return nil, "OUTCOME_RULE_NOT_IMPLEMENTED" end
    function api.ResolveFailure(reason) return nil, "FAILURE_POLICY_NOT_CONFIGURED" end
    return api
end
