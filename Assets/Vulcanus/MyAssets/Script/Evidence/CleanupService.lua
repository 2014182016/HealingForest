-- Healing Forest framework foundation.
-- Shared P1/P2 cleanup with start and completion revalidation.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class CleanupService: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type CleanupService: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "CleanupService"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local api = {}
    function api.Initialize()
        return dependencies.ActionTaskService.Register("Cleanup", {
            validate = function(state, task)
                local evidence = state.evidence[task.evidenceId]
                local player = state.participants[task.participantId]
                if not player or (player.role ~= "P1" and player.role ~= "P2") or not player.connected then return false, "PLAYER_UNAVAILABLE" end
                if not evidence or evidence.cleared or evidence.version ~= task.evidenceVersion then return false, "EVIDENCE_CHANGED" end
                return dependencies.WorldAdapter.CanReach(task.participantId, task.evidenceId, 1.4)
            end,
            complete = function(state, task)
                local evidence = state.evidence[task.evidenceId]
                evidence.cleared = true; evidence.state = "Cleared"
                dependencies.StateStore.Bump(evidence)
                return true
            end
        })
    end
    function api.Start(participantId, command)
        local evidence = dependencies.EvidenceService.Get(command.targetId)
        if not evidence or evidence.cleared then return false, "EVIDENCE_UNAVAILABLE" end
        if not dependencies.FrameworkSupport.IsNumber(evidence.cleanSeconds) or evidence.cleanSeconds <= 0 then return false, "CLEANUP_POLICY_REQUIRED" end
        return dependencies.ActionTaskService.Start(participantId, command, {
            kind = "Cleanup", evidenceId = evidence.id, evidenceVersion = evidence.version,
            duration = evidence.cleanSeconds, resources = {"evidence:" .. evidence.id},
            progressCollection = "evidence", progressId = evidence.id
        })
    end
    return api
end
