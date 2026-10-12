-- Healing Forest framework foundation.
-- Accept only server-authenticated participant IDs; register handlers explicitly.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class CommandGateway: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type CommandGateway: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "CommandGateway"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local store = dependencies.StateStore
    local ledger = dependencies.CommandLedger
    local support = dependencies.FrameworkSupport
    ---@type table<string, function>
    local handlers = {}
    local api = {}
    function api.Register(action, handler)
        if not support.IsId(action) or type(handler) ~= "function" then return false, "INVALID_HANDLER" end
        if handlers[action] ~= nil then return false, "HANDLER_ALREADY_REGISTERED" end
        handlers[action] = handler
        return true
    end
    function api.Handle(authenticatedParticipantId, command)
        if type(command) ~= "table" or not support.IsId(command.sessionId)
            or not support.IsInteger(command.epoch) or not support.IsInteger(command.commandId)
            or not support.IsId(command.action) then
            return { status = "Rejected", reason = "INVALID_COMMAND" }
        end
        local state = store.Read()
        local player = state and state.participants[authenticatedParticipantId]
        local function result(status, reason)
            return { status = status, reason = reason, sessionId = command.sessionId,
                participantId = authenticatedParticipantId, epoch = command.epoch,
                commandId = command.commandId, revision = state and state.revision or 0 }
        end
        if player == nil or command.sessionId ~= state.sessionId then return result("Rejected", "SESSION_OR_CALLER_INVALID") end
        if command.epoch ~= player.epoch then return result("Rejected", "STALE_EPOCH") end
        local previous, conflict = ledger.Lookup(command, authenticatedParticipantId)
        if previous == false then return result("Rejected", conflict) end
        if previous ~= nil then
            if previous.taskId ~= nil then
                local task = state.tasks[previous.taskId]
                if task ~= nil then previous.status = task.state; previous.reason = task.reason; previous.revision = state.revision end
            end
            return previous
        end
        local function reject(reason)
            local response = result("Rejected", reason)
            ledger.Record(command, authenticatedParticipantId, response)
            return response
        end
        if state.phase ~= "Running" or not dependencies.GameClock.IsActionTime() then return reject("SESSION_NOT_ACTIVE") end
        local handler = handlers[command.action]
        if handler == nil then return reject("ACTION_NOT_REGISTERED") end
        local policyOk, policyReason = dependencies.ActionPolicy.Check(state, authenticatedParticipantId, command)
        if not policyOk then return reject(policyReason) end
        local valid, reason = true, nil
        if command.action ~= "CancelTask" then valid, reason = store.CheckVersions(state, command.expectedVersions) end
        if not valid then return reject(reason) end
        local invoked, response = pcall(handler, authenticatedParticipantId, support.Copy(command))
        if not invoked or type(response) ~= "table" then
            dependencies.SessionRecovery.Abort("HANDLER_OUTCOME_UNKNOWN")
            response = result("Unknown", "HANDLER_OUTCOME_UNKNOWN")
        end
        response.sessionId = command.sessionId
        response.participantId = authenticatedParticipantId
        response.epoch = command.epoch
        response.commandId = command.commandId
        response.revision = store.Read().revision
        ledger.Record(command, authenticatedParticipantId, response)
        return support.Copy(response)
    end
    return api
end
