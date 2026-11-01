-- Healing Forest framework foundation.
-- Transport contract only. Encoding, authentication and RPC bindings must be explicitly supplied.
-- Execution: Local Server or Client. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class NetworkBridge: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type NetworkBridge: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "NetworkBridge"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local api = {}
    function api.SendCommand(command)
        local send = dependencies.Adapters.sendCommand
        if type(send) ~= "function" then return false, "RPC_TRANSPORT_UNCONFIRMED" end
        return send(dependencies.FrameworkSupport.Copy(command))
    end
    function api.ReceiveCommand(callerContext, command)
        local authenticate = dependencies.Adapters.authenticateCaller
        if type(authenticate) ~= "function" then return nil, "CALLER_AUTHENTICATION_UNCONFIRMED" end
        local participantId = authenticate(callerContext)
        if participantId == nil then return nil, "UNAUTHENTICATED" end
        if dependencies.Role ~= "Server" then return nil, "SERVER_ONLY" end
        return dependencies.CommandGateway.Handle(participantId, command)
    end
    function api.SendSnapshot(participantId)
        if dependencies.Role ~= "Server" then return false, "SERVER_ONLY" end
        local value, reason = dependencies.SnapshotService.Build(participantId)
        if value == nil then return false, reason end
        local send = dependencies.Adapters.sendSnapshot
        if type(send) ~= "function" then return false, "SNAPSHOT_TRANSPORT_UNCONFIRMED" end
        return send(participantId, value)
    end
    return api
end
