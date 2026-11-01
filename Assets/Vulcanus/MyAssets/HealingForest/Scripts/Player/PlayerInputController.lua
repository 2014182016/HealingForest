-- Healing Forest framework foundation.
-- Command construction only. Touch bindings and hold validation are separate adapters.
-- Execution: Client. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class PlayerInputController: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type PlayerInputController: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "PlayerInputController"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local sequence = 0
    local blocked = true
    local api = {}
    function api.SetBlocked(value) blocked = value == true end
    function api.Submit(action, payload)
        if blocked then return false, "INPUT_BLOCKED" end
        local snapshot = dependencies.ClientStateStore.Read()
        if not snapshot or snapshot.phase ~= "Running" then return false, "NOT_SYNCHRONIZED" end
        sequence = sequence + 1
        local command = dependencies.FrameworkSupport.Copy(payload or {})
        command.sessionId = snapshot.sessionId; command.epoch = snapshot.epoch
        command.commandId = sequence; command.action = action
        local tracked, reason = dependencies.ClientStateStore.Track(command)
        if not tracked then return false, reason end
        local sent, why = dependencies.NetworkBridge.SendCommand(command)
        -- Unknown send outcomes retain the original command ID in pending state.
        return sent, why, command
    end
    function api.ReleaseAll()
        blocked = true
        dependencies.InteractionSelector.Clear()
        local release = dependencies.Adapters.releaseInput
        if type(release) == "function" then release() end
    end
    return api
end
