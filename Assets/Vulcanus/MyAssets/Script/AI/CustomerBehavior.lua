-- Server-owned customer visits: entrance, seat, random order, meal and exit.
-- Engine-independent rules; clients render the authoritative timed route.
---@class CustomerBehavior: MetaTables
---@type CustomerBehavior: MetaTables
local this = __CREATOR__.new()
function this.GetClassName() return "CustomerBehavior" end
---@param dependencies table
---@return table
function this.Create(dependencies)
    local transitions = {Entering={Seated=true},Seated={Ordering=true},Ordering={Waiting=true},
        Waiting={Eating=true,Leaving=true},Eating={Leaving=true},Leaving={Exited=true}}
    local api = {}
    local copy=dependencies.FrameworkSupport.Copy
    function api.CanTransition(current,nextState)
        return transitions[current]~=nil and transitions[current][nextState]==true
    end
    local function phase(npc) return npc.behaviors and npc.behaviors.CustomerBehavior end
    local function move(npc,nextState,now)
        if not api.CanTransition(phase(npc),nextState) then return false,"INVALID_NPC_TRANSITION" end
        npc.behaviors.CustomerBehavior=nextState
        npc.history=npc.history or {}
        npc.history[#npc.history+1]={state=nextState,at=now}
        dependencies.StateStore.Bump(npc)
        return true
    end
    function api.Transition(npcId,nextState)
        return dependencies.StateStore.Commit(nil,function(state)
            if state.phase~="Running" then return false,"SESSION_NOT_ACTIVE" end
            local npc=state.npcs[npcId]
            if not npc then return false,"NPC_MISSING" end
            return move(npc,nextState,dependencies.GameClock.Now())
        end)
    end
    local function flow(state) return state.metadata.stage.customerFlow end
    local function releaseTable(state,order)
        local station=state.stations[order.tableId]
        if station and station.orderId==order.id then
            station.orderId=nil;dependencies.StateStore.Bump(station)
        end
    end
    ---@param points table
    ---@param now number
    ---@param speed number
    ---@return table
    local function journey(points,now,speed)
        local times={0}
        for i=2,#points do
            local a,b=points[i-1],points[i]
            times[i]=times[i-1]+math.sqrt((b.x-a.x)^2+(b.y-a.y)^2+(b.z-a.z)^2)/speed
        end
        return {points=copy(points),times=times,startedAt=now,duration=math.max(.01,times[#times])}
    end
    local function depart(state,npc,now)
        local ok,why=move(npc,"Leaving",now);if not ok then return false,why end
        local points={}
        for i=#npc.entryRoute,1,-1 do points[#points+1]=npc.entryRoute[i] end
        npc.motion=journey(points,now,flow(state).walkSpeed)
        npc.position=copy(points[1]);npc.nextAt=now+npc.motion.duration
        return true
    end
    function api.BuildOrder(index,now,state)
        local stage=state.metadata.stage
        local last=state.metadata.lastCustomerArrivalAt
        if last and now<last+flow(state).arrivalInterval then return nil,"NO_AVAILABLE_CUSTOMER" end
        local visitors=0
        for _,npc in pairs(state.npcs) do
            if npc.kind=="Customer" and phase(npc)~="Exited" then visitors=visitors+1 end
        end
        if visitors>=4 then return nil,"NO_AVAILABLE_CUSTOMER" end
        for offset=0,#stage.orderTables-1 do
            local tableId=stage.orderTables[(index-1+offset)%#stage.orderTables+1]
            local station=state.stations[tableId]
            if station and not station.orderId then
                -- Reserving a seat does not issue a recipe or start its patience clock.
                return {id=state.sessionId..":order:"..index,tableId=tableId,
                    scheduleIndex=index,state="Arriving"}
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
        local seat=station.customerSeat
        local entrance=state.metadata.customerEntrance
        if not seat or not entrance then return false,"CUSTOMER_ROUTE_REQUIRED" end
        -- Start outside whichever end of the room contains the entrance.
        local outsideZ=entrance.z+(entrance.z>seat.z and 3 or -3)
        local route={{x=entrance.x,y=entrance.y,z=outsideZ},
            {x=entrance.x,y=entrance.y,z=entrance.z},
            {x=entrance.x,y=seat.y,z=seat.z+1.1},
            {x=seat.x,y=seat.y,z=seat.z+1.1},copy(seat)}
        local motion=journey(route,now,flow(state).walkSpeed)
        if now+motion.duration>=state.metadata.stage.duration then return false,"CUSTOMER_TOO_LATE" end
        local npc={id=id,kind="Customer",tableId=order.tableId,orderId=order.id,version=1,
            presentationHidden=false,behaviors={CustomerBehavior="Entering"},history={{state="Entering",at=now}},
            entryRoute=route,motion=motion,position=copy(route[1]),yaw=0,seatYaw=station.customerYaw or 180,
            nextAt=now+motion.duration}
        state.npcs[id]=npc;order.customerId=id;station.orderId=order.id
        state.metadata.lastCustomerArrivalAt=now
        order.state="Arriving";order.createdAt=nil;order.deadline=nil;order.recipeId=nil
        dependencies.StateStore.Bump(station)
        return true
    end
    function api.Served(state,order)
        local npc=order.customerId and state.npcs[order.customerId]
        if not npc then return true end -- isolated legacy mission fixtures
        local now=dependencies.GameClock.Now()
        local ok,why=move(npc,"Eating",now);if not ok then return false,why end
        order.state="Eating";npc.nextAt=now+flow(state).eatSeconds
        return true
    end
    function api.Expired(state,order)
        -- Called inside the same atomic commit as Active -> Expired.
        local ledger=state.metadata.orderPenalties or {}
        state.metadata.orderPenalties=ledger
        if not ledger[order.id] then
            local balance=math.max(0,state.metadata.gold or 0)
            local amount=math.min(balance,flow(state).timeoutGoldPenalty)
            ledger[order.id]={orderId=order.id,gold=amount,at=dependencies.GameClock.Now()}
            state.metadata.gold=balance-amount
            state.metadata.lastOrderPenalty=copy(ledger[order.id])
        end
        local npc=order.customerId and state.npcs[order.customerId]
        if not npc or phase(npc)=="Leaving" or phase(npc)=="Exited" then return true end
        return depart(state,npc,dependencies.GameClock.Now())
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
        for _,npc in pairs(dependencies.StateStore.Read().npcs) do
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
                    if phase(npc)=="Entering" and at<state.metadata.stage.duration then
                        move(npc,"Seated",at);move(npc,"Ordering",at)
                        local pool=state.metadata.stage.recipePool
                        local choose=dependencies.Adapters.chooseCustomerRecipe or math.random
                        local index=choose(#pool)
                        if type(index)~="number" or index%1~=0 or index<1 or index>#pool then return false,"INVALID_RANDOM_RECIPE" end
                        order.recipeId=pool[index];order.state="Active";order.createdAt=at
                        order.deadline=math.min(state.metadata.stage.duration,at+flow(state).patienceSeconds)
                        dependencies.StateStore.Bump(order)
                        move(npc,"Waiting",at);npc.position=copy(npc.entryRoute[#npc.entryRoute])
                        npc.yaw=npc.seatYaw;npc.motion=nil;npc.nextAt=nil;changed=true
                    elseif phase(npc)=="Eating" then
                        local ok,why=depart(state,npc,at);if not ok then return false,why end
                        order.state="Served";dependencies.StateStore.Bump(order);changed=true
                    end
                    if phase(npc)=="Leaving" and now>=npc.nextAt then
                        move(npc,"Exited",npc.nextAt);npc.position=copy(npc.entryRoute[1])
                        npc.nextAt=nil;npc.motion=nil;changed=true
                        if order.state=="Closed" or order.state=="Expired" then releaseTable(state,order) end
                    end
                end
            end
            return changed,"NO_CHANGE"
        end)
    end
    return api
end
