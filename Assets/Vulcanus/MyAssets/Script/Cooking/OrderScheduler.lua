-- Healing Forest framework foundation.
-- Stage_01 six scheduled orders, active cap two, no patience timer while deferred.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class OrderScheduler: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type OrderScheduler: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "OrderScheduler"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local schedule = {10, 40, 80, 130, 190, 240}
    local resolved = {}
    local api = {}
    function api.Tick()
        local now = dependencies.GameClock.Now()
        local state = dependencies.StateStore.Read()
        if not state or state.phase ~= "Running" then return false, "SESSION_NOT_ACTIVE" end
        local active = 0
        for _, order in pairs(state.orders) do if order.state == "Active" then active = active + 1 end end
        for index, due in ipairs(schedule) do
            if not resolved[index] and now >= due then
                if now > 260 then resolved[index] = "Cancelled"
                elseif active < 2 then
                    local build = dependencies.Adapters.buildScheduledOrder
                    if type(build) ~= "function" then return false, "ORDER_CONTENT_BINDING_REQUIRED" end
                    local order, reason = build(index, now, state)
                    if not order then return false, reason or "NO_AVAILABLE_CUSTOMER" end
                    if type(order.id) ~= "string" or type(order.deadline) ~= "number" or order.deadline <= now then return false, "INVALID_ORDER" end
                    order.deadline = math.min(300, order.deadline); order.createdAt = now; order.state = "Active"; order.version = 1
                    local ok, why = dependencies.StateStore.Commit(nil, function(draft)
                        if draft.orders[order.id] then return false, "ORDER_ID_EXISTS" end
                        draft.orders[order.id] = dependencies.FrameworkSupport.Copy(order)
                        return true
                    end)
                    if not ok then return false, why end
                    resolved[index] = "Issued"; active = active + 1
                end
            end
        end
        return true
    end
    function api.ScheduleStatus() return dependencies.FrameworkSupport.Copy(resolved) end
    function api.Expire()
        local now = dependencies.GameClock.Now()
        return dependencies.StateStore.Commit(nil, function(state)
            if state.phase ~= "Running" then return false, "SESSION_NOT_ACTIVE" end
            local changed = false
            for _, order in pairs(state.orders) do
                if order.state == "Active" and now >= order.deadline then
                    order.state = "Expired"; dependencies.StateStore.Bump(order); changed = true
                end
            end
            return changed, "NO_CHANGE"
        end)
    end
    return api
end
