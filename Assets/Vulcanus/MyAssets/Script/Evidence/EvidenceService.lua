-- Healing Forest framework foundation.
-- Logical evidence registry. Existence never raises suspicion automatically.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class EvidenceService: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type EvidenceService: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "EvidenceService"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local api = {}
    function api.Get(id)
        local state = dependencies.StateStore.Read()
        return state and state.evidence[id]
    end
    function api.VisibleCandidates()
        local state = dependencies.StateStore.Read()
        local result = {}
        if not state then return result end
        for _, evidence in pairs(state.evidence) do
            if not evidence.cleared and evidence.state == "Visible" then result[#result + 1] = evidence end
        end
        return result
    end
    function api.SetHidden(id, hidden, expectedVersion)
        return dependencies.StateStore.Commit(nil, function(state)
            if state.phase ~= "Running" then return false, "SESSION_NOT_ACTIVE" end
            local evidence = state.evidence[id]
            if not evidence or evidence.cleared or evidence.version ~= expectedVersion then return false, "EVIDENCE_CHANGED" end
            evidence.state = hidden and "Hidden" or "Visible"
            dependencies.StateStore.Bump(evidence)
            return true
        end)
    end
    return api
end
