-- Healing Forest framework foundation.
-- Server-owned customer visits; character art/navigation are deliberately not instantiated.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class CustomerBehavior: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type CustomerBehavior: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "CustomerBehavior"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local transitions = { Entering = { Seated = true }, Seated = { Ordering = true }, Ordering = { Waiting = true }, Waiting = { Eating = true, Leaving = true }, Eating = { Leaving = true }, Leaving = { Exited = true } }
    local api = {}
    function api.CanTransition(current, nextState)
        return transitions[current] ~= nil and transitions[current][nextState] == true
    end
    function api.Transition(npcId, nextState)
        return dependencies.StateStore.Commit(nil, function(state)
            if state.phase ~= "Running" then return false, "SESSION_NOT_ACTIVE" end
            local npc = state.npcs[npcId]
            if not npc then return false, "NPC_MISSING" end
            local current = npc.behaviors and npc.behaviors["CustomerBehavior"]
            if not api.CanTransition(current, nextState) then return false, "INVALID_NPC_TRANSITION" end
            npc.behaviors["CustomerBehavior"] = nextState
            dependencies.StateStore.Bump(npc)
            return true
        end)
    end
    local function phase(npc) return npc.behaviors and npc.behaviors.CustomerBehavior end
    local function move(npc,nextState,now)
        local current=phase(npc)
        if not api.CanTransition(current,nextState) then return false,"INVALID_NPC_TRANSITION" end
        npc.behaviors.CustomerBehavior=nextState
        npc.history=npc.history or {}
        npc.history[#npc.history+1]={state=nextState,at=now}
        dependencies.StateStore.Bump(npc)
        return true
    end
    local function flow(state) return state.metadata.stage.customerFlow end
    local function releaseTable(state,order)
        local station=state.stations[order.tableId]
        if station and station.orderId==order.id then station.orderId=nil;dependencies.StateStore.Bump(station) end
    end
    function api.BuildOrder(index,now,state)
        local stage=state.metadata.stage
        -- Rotate starting seats while keeping occupied/unclean tables unavailable.
        for offset=0,#stage.orderTables-1 do
            local tableId=stage.orderTables[(index-1+offset)%#stage.orderTables+1]
            local station=state.stations[tableId]
            if station and not station.orderId then
                return {id=state.sessionId..":order:"..index,tableId=tableId,scheduleIndex=index,
                    recipeId=stage.recipePool[(index-1)%#stage.recipePool+1],
                    deadline=math.min(stage.duration,now+flow(state).patienceSeconds)}
            end
        end
        return nil,"NO_AVAILABLE_CUSTOMER"
    end
    function api.Arrived(state,order)
        local now=dependencies.GameClock.Now()
        local station=state.stations[order.tableId]
        if not station or station.orderId then return false,"TABLE_OCCUPIED" end
        local id=state.sessionId..":customer:"..order.scheduleIndex
        if state.npcs[id] then return false,"CUSTOMER_ALREADY_EXISTS" end
        local npc={id=id,kind="Customer",tableId=order.tableId,orderId=order.id,version=1,
            presentationHidden=true,behaviors={CustomerBehavior="Entering"},history={{state="Entering",at=now}}}
        state.npcs[id]=npc;order.customerId=id;station.orderId=order.id
        -- No navigation model yet: arrival/seat/order are logical transitions at the scheduled time.
        move(npc,"Seated",now);move(npc,"Ordering",now);move(npc,"Waiting",now)
        dependencies.StateStore.Bump(station)
        return true
    end
    function api.Served(state,order)
        local npc=order.customerId and state.npcs[order.customerId]
        if not npc then return true end -- legacy isolated mission fixtures
        local now=dependencies.GameClock.Now()
        local ok,why=move(npc,"Eating",now);if not ok then return false,why end
        order.state="Eating";npc.nextAt=now+flow(state).eatSeconds
        return true
    end
    function api.Expired(state,order)
        local npc=order.customerId and state.npcs[order.customerId]
        if not npc then return true end
        local now=dependencies.GameClock.Now()
        local ok,why=move(npc,"Leaving",now);if not ok then return false,why end
        npc.nextAt=now+flow(state).leaveSeconds
        return true
    end
    function api.Cleaned(state,orderId)
        local order=state.orders[orderId]
        if not order or order.state~="Washing" then return false,"ORDER_NOT_WASHING" end
        order.state="Closed";order.cleanedAt=dependencies.GameClock.Now();dependencies.StateStore.Bump(order)
        local npc=order.customerId and state.npcs[order.customerId]
        if not npc or phase(npc)=="Exited" then releaseTable(state,order) end
        return true
    end
    function api.NextDeadline()
        local now,nextAt=dependencies.GameClock.Now(),nil
        local state=dependencies.StateStore.Read()
        for _,npc in pairs(state.npcs) do
            if npc.nextAt and npc.nextAt>now and (not nextAt or npc.nextAt<nextAt) then nextAt=npc.nextAt end
        end
        return nextAt
    end
    function api.Tick()
        local now=dependencies.GameClock.Now()
        return dependencies.StateStore.Commit(nil,function(state)
            if state.phase~="Running" then return false,"SESSION_NOT_ACTIVE" end
            local changed=false
            for _,npc in pairs(state.npcs) do
                if npc.kind=="Customer" and npc.nextAt and now>=npc.nextAt then
                    local at=npc.nextAt
                    local order=state.orders[npc.orderId]
                    if phase(npc)=="Eating" then
                        move(npc,"Leaving",at);npc.nextAt=at+flow(state).leaveSeconds
                        order.state="Served";dependencies.StateStore.Bump(order);changed=true
                    end
                    if phase(npc)=="Leaving" and now>=npc.nextAt then
                        move(npc,"Exited",npc.nextAt);npc.nextAt=nil;changed=true
                        if order.state=="Closed" or order.state=="Expired" then releaseTable(state,order) end
                    end
                end
            end
            return changed,"NO_CHANGE"
        end)
    end
    return api
end
