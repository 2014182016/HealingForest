-- Healing Forest framework foundation.
-- Fail-closed recipient projection; never broadcasts the authoritative root containing target answers.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class SnapshotService: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type SnapshotService: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "SnapshotService"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local api = {}
    function api.Build(participantId)
        local state = dependencies.StateStore.Read()
        if not state or not state.participants[participantId] then return nil, "UNKNOWN_PARTICIPANT" end
        local project = dependencies.Adapters.projectSnapshot
        if type(project) ~= "function" then return nil, "RECIPIENT_PROJECTION_REQUIRED" end
        local payload, reason = project(state, participantId)
        if type(payload) ~= "table" then return nil, reason or "INVALID_PROJECTION" end
        payload.sessionId = state.sessionId; payload.revision = state.revision
        payload.epoch = state.participants[participantId].epoch
        return dependencies.FrameworkSupport.Copy(payload)
    end
    return api
end
