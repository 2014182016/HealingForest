-- Healing Forest framework foundation.
-- Explicit composition root. Factories are local GetLua() tables; no require path or runtime asset loading assumed.
-- Execution: Local Server or Client. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class FrameworkBootstrap: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type FrameworkBootstrap: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "FrameworkBootstrap"
end

---@param dependencies table|nil
---@return table
function this.Create(dependencies)
    local order = {"FrameworkSupport", "GameClock", "DomainEventBus", "StateStore", "CommandLedger", "ClientStateStore", "WorldAdapter", "ActionPolicy", "ActionTaskService", "GameSession", "ResultEvaluator", "SessionRecovery", "TelemetryRecorder", "ProgressionService", "ConfigurationCatalog", "CommandGateway", "SnapshotService", "NetworkBridge", "StageResult", "Command", "ActionResult", "SessionSnapshot", "Participant", "CarryItem", "FoodItem", "Order", "CookingStation", "DiningTable", "MissionInstance", "NpcAgent", "EvidenceInstance", "StageData", "BalanceData", "RecipeData", "MissionData", "EvidenceData", "CustomerProfile", "TargetProfile", "AIProfile", "InspectionData", "ScoreData", "MobileUXData", "PerformanceProfile", "InventoryService", "InteractionSelector", "PlayerInputController", "PingService", "OrderScheduler", "CookingService", "ServingService", "IMissionRule", "MissionConditionReader", "FoodMissionRule", "SyncMissionRule", "MissionDirector", "TargetIntelService", "EvidenceService", "WitnessService", "SuspicionService", "CleanupService", "PerceptionService", "InspectionDirector", "CustomerBehavior", "TargetBehavior", "GuardBehavior", "InspectorBehavior", "ClientPresenter", "HudView", "FeedbackPresenter", "CameraController", "AppLifecycleBridge", "StageDirector"}
    local client = {FrameworkSupport = true, DomainEventBus = true, ConfigurationCatalog = true, TelemetryRecorder = true, ClientStateStore = true, WorldAdapter = true, NetworkBridge = true, PlayerInputController = true, InteractionSelector = true, ClientPresenter = true, HudView = true, FeedbackPresenter = true, CameraController = true, AppLifecycleBridge = true, Command = true, ActionResult = true, SessionSnapshot = true, StageData = true, BalanceData = true, RecipeData = true, MissionData = true, EvidenceData = true, CustomerProfile = true, TargetProfile = true, AIProfile = true, InspectionData = true, ScoreData = true, MobileUXData = true, PerformanceProfile = true}
    local api = {}
    function api.Build(factories, role, adapters)
        if role ~= "Server" and role ~= "Client" then return nil, "INVALID_EXECUTION_ROLE" end
        if type(factories) ~= "table" then return nil, "FACTORIES_REQUIRED" end
        local registry = { Role = role, Adapters = adapters or {} }
        local presentation = registry.Adapters.presentation
        if role == "Client" and presentation and type(presentation.BindAdapters) == "function" then
            presentation.BindAdapters(registry.Adapters)
        end
        for _, name in ipairs(order) do
            if role == "Server" or client[name] then
                local factory = factories[name]
                if not factory or type(factory.Create) ~= "function" then return nil, "MISSING_FACTORY:" .. name end
                registry[name] = factory.Create(registry)
            end
        end
        if role == "Server" then
            local ok, reason = registry.CleanupService.Initialize()
            if not ok then return nil, reason end
            registry.DomainEventBus.Subscribe("WITNESS_EVENT", function(_, event)
                registry.SuspicionService.Apply(event.eventId, event.severity, "Witness")
            end)
            registry.CommandGateway.Register("Transfer", function(playerId, command)
                local okTransfer, detail = registry.InventoryService.Transfer(playerId, command.receiverId, command.itemId, command.itemVersion)
                return { status = okTransfer and "Completed" or "Rejected", reason = detail }
            end)
            registry.CommandGateway.Register("ExecuteMission", function(playerId, command)
                local accepted, detail = registry.MissionDirector.Execute(playerId, command)
                return { status = accepted and "Completed" or "Rejected", reason = detail }
            end)
            registry.CommandGateway.Register("Cleanup", function(playerId, command)
                local started, detail = registry.CleanupService.Start(playerId, command)
                return { status = started and "Started" or "Rejected", reason = started and nil or detail, taskId = started and detail or nil }
            end)
            registry.CommandGateway.Register("CancelTask", function(playerId, command)
                local cancelled, detail = registry.ActionTaskService.Cancel(playerId, command.epoch, command.taskId)
                return { status = cancelled and (detail == "Completed" and "AlreadyCompleted" or "Cancelled") or "Rejected", reason = detail, taskId = command.taskId }
            end)
            registry.CommandGateway.Register("Serve", function(playerId, command)
                local served, detail = registry.ServingService.Serve(playerId, command.itemId, command.orderId, command.itemVersion, command.orderVersion)
                return { status = served and "Completed" or "Rejected", reason = detail }
            end)
        end
        return registry
    end
    function api.BuildFromScripts(scriptObjects, role, adapters)
        if type(scriptObjects) ~= "table" then return nil, "LOCAL_SCRIPT_REFERENCES_REQUIRED" end
        local factories = {}
        for _, scriptObject in ipairs(scriptObjects) do
            local factory = scriptObject:GetLua()
            if factory == nil or type(factory.GetClassName) ~= "function" then return nil, "FACTORY_NOT_READY" end
            local name = factory.GetClassName()
            if factories[name] ~= nil then return nil, "DUPLICATE_FACTORY:" .. name end
            factories[name] = factory
        end
        return api.Build(factories, role, adapters)
    end
    return api
end
