-- Healing Forest framework foundation.
-- Six spaced visits; arriving customers reserve an active-order slot without a patience timer.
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

    local resolved = {}
    local api = {}
    local function rules(state)
        local stage=state.metadata and state.metadata.stage
        return stage and stage.customerFlow or {schedule={10,40,80,130,190,240},maxActive=2,cutoff=260}
    end
    local function publish(state,index,status)
        state.metadata.orderSchedule=state.metadata.orderSchedule or {}
        state.metadata.orderSchedule[index]=status
    end
    function api.Tick()
        local now=dependencies.GameClock.Now()
        local state=dependencies.StateStore.Read()
        if not state or state.phase~="Running" then return false,"SESSION_NOT_ACTIVE" end
        local config=rules(state)
        for index,due in ipairs(config.schedule) do
            if not resolved[index] and now>=due then
                state=dependencies.StateStore.Read()
                local active=0
                for _,order in pairs(state.orders) do if order.state=="Active" or order.state=="Arriving" then active=active+1 end end
                if now>config.cutoff then
                    local ok,why=dependencies.StateStore.Commit(nil,function(draft) publish(draft,index,"Cancelled");return true end)
                    if not ok then return false,why end
                    resolved[index]="Cancelled"
                elseif active<config.maxActive then
                    local build=dependencies.Adapters.buildScheduledOrder
                    if type(build)~="function" then return false,"ORDER_CONTENT_BINDING_REQUIRED" end
                    local order,reason=build(index,now,state)
                    if not order then
                        if reason~="NO_AVAILABLE_CUSTOMER" then return false,reason or "ORDER_CONTENT_BINDING_REQUIRED" end
                    else
                        if type(order.id)~="string" then return false,"INVALID_ORDER" end
                        if order.state~="Arriving" then
                            if type(order.deadline)~="number" or order.deadline<=now then return false,"INVALID_ORDER" end
                            order.deadline=math.min(dependencies.GameClock.Duration(),order.deadline)
                            order.createdAt=now;order.state="Active"
                        end
                        order.version=1
                        local ok,why=dependencies.StateStore.Commit(nil,function(draft)
                            if draft.orders[order.id] then return false,"ORDER_ID_EXISTS" end
                            local current=dependencies.FrameworkSupport.Copy(order)
                            draft.orders[order.id]=current
                            local hook=dependencies.Adapters.onOrderIssued
                            if hook then local accepted,why=hook(draft,current);if not accepted then return false,why end end
                            publish(draft,index,"Issued")
                            return true
                        end)
                        if not ok then return false,why end
                        resolved[index]="Issued"
                    end
                end
            end
        end
        return true
    end
    function api.ScheduleStatus() return dependencies.FrameworkSupport.Copy(resolved) end
    function api.Expire()
        local now=dependencies.GameClock.Now()
        return dependencies.StateStore.Commit(nil,function(state)
            if state.phase~="Running" then return false,"SESSION_NOT_ACTIVE" end
            local changed=false
            for _,order in pairs(state.orders) do
                if order.state=="Active" and now>=order.deadline then
                    order.state="Expired";dependencies.StateStore.Bump(order);changed=true
                    local hook=dependencies.Adapters.onOrderExpired
                    if hook then local ok,why=hook(state,order);if not ok then return false,why end end
                end
            end
            return changed,"NO_CHANGE"
        end)
    end
    function api.NextDeadline()
        local state=dependencies.StateStore.Read()
        local config=rules(state)
        local now,nextAt=dependencies.GameClock.Now(),nil
        local function offer(at) if at>now and (not nextAt or at<nextAt) then nextAt=at end end
        for index,due in ipairs(config.schedule) do if not resolved[index] then offer(due);offer(config.cutoff+.001) end end
        for _,order in pairs(state.orders) do if order.state=="Active" then offer(order.deadline) end end
        local last=state.metadata.lastCustomerArrivalAt
        if last and config.arrivalInterval then offer(last+config.arrivalInterval) end
        return nextAt
    end
    return api
end
