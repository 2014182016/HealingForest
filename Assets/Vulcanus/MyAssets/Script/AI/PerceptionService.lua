-- Healing Forest framework foundation.
-- Sensing boundary; recognition is explicitly requested after content-specific filtering.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class PerceptionService: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type PerceptionService: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "PerceptionService"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local api = {}
    function api.Inspect(npcId, evidenceId)
        local evidence = dependencies.EvidenceService.Get(evidenceId)
        if not evidence or evidence.cleared or evidence.state ~= "Visible" then return false, "NOT_PERCEIVABLE" end
        local filter = dependencies.Adapters.recognizeEvidence
        if type(filter) ~= "function" then return false, "NPC_RECOGNITION_POLICY_REQUIRED" end
        local recognized, severity = filter(npcId, evidence)
        if not recognized then return false, "NOT_RECOGNIZED" end
        return dependencies.WitnessService.Recognize(npcId, "evidence:" .. evidenceId, evidenceId, severity)
    end
    return api
end
