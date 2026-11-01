-- Healing Forest framework foundation.
-- Builds display models only from authorized client state.
-- Execution: Client. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class ClientPresenter: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type ClientPresenter: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "ClientPresenter"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local api = {}
    function api.Refresh()
        local state = dependencies.ClientStateStore.Read()
        if not state then return false, "NOT_SYNCHRONIZED" end
        local model = { phase = state.phase, stageTime = state.stageTime, orders = state.orders,
            missions = state.missions, suspicion = state.suspicion, participants = state.participants, result = state.result }
        local ok, reason = dependencies.HudView.Render(model)
        if not ok then return ok, reason end
        -- This receives only the already-authorized ClientStateStore projection.
        local present = dependencies.Adapters and dependencies.Adapters.presentScene
        if type(present) == "function" then
            return present(dependencies.FrameworkSupport.Copy(state))
        end
        return ok, reason
    end
    return api
end
