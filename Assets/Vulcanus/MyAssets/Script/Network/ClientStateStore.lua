-- Healing Forest framework foundation.
-- Atomic snapshot replacement; authorized session transitions are separate from snapshot messages.
-- Execution: Client. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class ClientStateStore: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type ClientStateStore: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "ClientStateStore"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local support = dependencies.FrameworkSupport
    ---@type table|nil
    local snapshot = nil
    local sessionId = nil
    local pending = {}
    local api = {}
    function api.AuthorizeSession(id)
        if not support.IsId(id) then return false, "INVALID_SESSION_ID" end
        if id == sessionId then return true end
        sessionId = id; snapshot = nil; pending = {}
        return true
    end
    function api.Apply(value)
        if type(value) ~= "table" or value.sessionId ~= sessionId then return false, "WRONG_SESSION" end
        if not support.IsInteger(value.revision) or not support.IsInteger(value.epoch) then return false, "INVALID_SNAPSHOT" end
        if snapshot and value.revision <= snapshot.revision then return false, "STALE_SNAPSHOT" end
        local validate = dependencies.Adapters.validateSnapshot
        if type(validate) ~= "function" then return false, "SNAPSHOT_SCHEMA_VALIDATOR_REQUIRED" end
        local valid, reason = validate(support.Copy(value))
        if not valid then return false, reason end
        if snapshot == nil or snapshot.epoch ~= value.epoch then pending = {} end
        snapshot = support.Copy(value)
        return true
    end
    function api.Read() return support.Copy(snapshot) end
    function api.Track(command)
        if not snapshot or command.sessionId ~= sessionId or command.epoch ~= snapshot.epoch then return false, "NOT_SYNCHRONIZED" end
        if pending[command.commandId] then return false, "COMMAND_PENDING" end
        pending[command.commandId] = support.Copy(command)
        return true
    end
    function api.Resolve(response)
        if type(response) ~= "table" or not snapshot or response.sessionId ~= sessionId or response.epoch ~= snapshot.epoch then return false, "STALE_RESPONSE" end
        pending[response.commandId] = nil
        -- Never overwrite snapshot with an older action response.
        return true
    end
    return api
end
