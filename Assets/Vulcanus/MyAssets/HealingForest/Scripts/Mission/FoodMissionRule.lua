-- Healing Forest framework foundation.
-- C2 uses the same item and attempt for distinct P1 preparation and P2 execution.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class FoodMissionRule: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type FoodMissionRule: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "FoodMissionRule"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local api = {}
    function api.CheckPreparation(context)
        local p, m, item = context.participant, context.mission, context.item
        if not p or p.role ~= "P1" then return false, "P1_PREPARATION_ONLY" end
        if not m or m.state ~= "Prepare" or not item or item.quality ~= "Ready" then return false, "PREPARATION_NOT_READY" end
        return true
    end
    function api.CheckExecution(context)
        local p, m, item, target = context.participant, context.mission, context.item, context.target
        if context.phase ~= "Running" or context.now >= 300 then return false, "SESSION_NOT_ACTIVE" end
        if not p or p.role ~= "P2" then return false, "P2_EXECUTION_ONLY" end
        if not m or m.state ~= "Ready" or not item or not target then return false, "EXECUTION_NOT_READY" end
        if target.kind ~= "Customer" and target.kind ~= "Target" then return false, "TARGET_NOT_EXECUTABLE" end
        if not context.preparer or context.preparer.role ~= "P1" then return false, "P1_PREPARATION_REQUIRED" end
        if item.ownerId ~= p.id or item.handedTo ~= p.id or item.preparedBy == nil or item.preparedBy == p.id
            or item.missionId ~= m.id or item.attemptId ~= m.attemptId or m.itemId ~= item.id then
            return false, "C2_LINEAGE_INVALID"
        end
        if context.now < (m.executeFrom or 0) or context.now >= (m.executeUntil or 300) then return false, "MISSION_WINDOW_CLOSED" end
        return true
    end
    function api.BuildOutcome(context)
        local valid, reason = api.CheckExecution(context)
        if not valid then return nil, reason end
        if context.target.id ~= context.mission.targetId then return { fatalTargetError = true } end
        if type(context.mission.evidenceDefinitions) ~= "table" then return nil, "EVIDENCE_POLICY_REQUIRED" end
        return { fatalTargetError = false, evidenceDefinitions = dependencies.FrameworkSupport.Copy(context.mission.evidenceDefinitions) }
    end
    function api.ResolveFailure(reason)
        if reason == "FATAL_TARGET_ERROR" then return "StageFailure" end
        return "RevalidatePreparation"
    end
    return api
end
