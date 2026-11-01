-- Healing Forest framework foundation.
-- Deduplicates presentation event IDs; snapshot application must not replay events.
-- Execution: Client. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class FeedbackPresenter: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type FeedbackPresenter: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "FeedbackPresenter"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local shown = {}
    local api = {}
    function api.Show(event)
        if type(event) ~= "table" or not dependencies.FrameworkSupport.IsId(event.id) then return false, "INVALID_FEEDBACK" end
        if shown[event.id] then return true, "ALREADY_SHOWN" end
        local present = dependencies.Adapters.presentFeedback
        if type(present) ~= "function" then return false, "FEEDBACK_COMPONENTS_NOT_BOUND" end
        local ok, reason = present(dependencies.FrameworkSupport.Copy(event))
        if ok then shown[event.id] = true end
        return ok, reason
    end
    function api.ResetForNewSession() shown = {} end
    return api
end
