-- Healing Forest framework foundation.
-- Release input before notifying the server. Local focus alone cannot resume gameplay.
-- Execution: Client. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class AppLifecycleBridge: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type AppLifecycleBridge: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "AppLifecycleBridge"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local api = {}
    function api.SetForeground(isForeground)
        dependencies.PlayerInputController.ReleaseAll()
        local notify = dependencies.Adapters.notifyAppState
        if type(notify) ~= "function" then return false, "APP_STATE_TRANSPORT_UNCONFIRMED" end
        return notify(isForeground == true)
    end
    function api.ConfirmResumed()
        local state = dependencies.ClientStateStore.Read()
        if not state or state.phase ~= "Running" then return false, "AUTHORITATIVE_RESUME_REQUIRED" end
        dependencies.PlayerInputController.SetBlocked(false)
        return true
    end
    return api
end
