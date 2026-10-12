-- Healing Forest framework foundation.
-- Copy-on-write root state. Single synchronous writer; failed mutations never publish partial state.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class StateStore: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type StateStore: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "StateStore"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local support = dependencies.FrameworkSupport
    ---@type table|nil
    local root = nil
    local writing = false
    local api = {}
    function api.Initialize(sessionId)
        if root ~= nil then return false, "SESSION_ALREADY_INITIALIZED" end
        if not support.IsId(sessionId) then return false, "INVALID_SESSION_ID" end
        root = {
            sessionId = sessionId, revision = 0, phase = "Lobby", stageTime = 0,
            participants = {}, items = {}, orders = {}, stations = {}, tables = {},
            missions = {}, evidence = {}, npcs = {}, tasks = {}, locks = {},
            suspicion = 0, fatalTargetError = false, result = nil,
            pauseTotal = 0, metadata = {}
        }
        return true
    end
    function api.Read() return support.Copy(root) end
    function api.Commit(expectedRevision, mutator)
        if root == nil then return false, "STATE_NOT_INITIALIZED" end
        if writing then return false, "NESTED_COMMIT" end
        if expectedRevision ~= nil and expectedRevision ~= root.revision then return false, "REVISION_CONFLICT" end
        if type(mutator) ~= "function" then return false, "INVALID_MUTATOR" end
        writing = true
        local candidate = support.Copy(root)
        local invoked, accepted, reason = pcall(mutator, candidate)
        writing = false
        if not invoked then return false, "MUTATOR_ERROR:" .. tostring(accepted) end
        if accepted ~= true then return false, reason or "CHANGE_REJECTED" end
        if candidate.sessionId ~= root.sessionId then return false, "SESSION_CHANGE_FORBIDDEN" end
        if root.result ~= nil and (not support.Equal(root.result, candidate.result) or candidate.phase ~= root.phase) then
            return false, "FINAL_RESULT_IMMUTABLE"
        end
        candidate.revision = root.revision + 1
        root = support.Copy(candidate)
        return true, root.revision
    end
    function api.CheckVersions(state, expected)
        if type(expected) ~= "table" then return false, "VERSIONS_REQUIRED" end
        for _, reference in ipairs(expected) do
            if type(reference) ~= "table" or not support.IsId(reference.collection)
                or not support.IsId(reference.id) or not support.IsInteger(reference.version) then
                return false, "INVALID_RESOURCE_VERSION"
            end
            local collection = state[reference.collection]
            if type(collection) ~= "table" then return false, "INVALID_RESOURCE_COLLECTION" end
            local entity = collection[reference.id]
            if type(entity) ~= "table" or entity.version ~= reference.version then return false, "RESOURCE_VERSION_CONFLICT" end
        end
        return true
    end
    function api.Bump(entity) entity.version = (entity.version or 0) + 1 end
    return api
end
