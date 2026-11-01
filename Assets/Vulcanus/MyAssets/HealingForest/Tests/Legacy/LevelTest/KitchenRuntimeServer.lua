-- Server-authoritative service missions with per-recipe, session-only team gold.
-- Factories execute locally on the server; all UI/input arrives through authenticated RPC.
-- Recipe policy: preserve the same ingredient on cancellation; transform only on completion.
---@class KitchenRuntimeServer: MetaTables
---@type KitchenRuntimeServer: MetaTables
local this = __CREATOR__.new()
local json = nil
this.Client = __EX_VARIABLE__.clientScript()
this.FrameworkSupportFactory = __EX_VARIABLE__.serverScript()
this.GameClockFactory = __EX_VARIABLE__.serverScript()
this.StateStoreFactory = __EX_VARIABLE__.serverScript()
this.CommandLedgerFactory = __EX_VARIABLE__.serverScript()
this.ActionPolicyFactory = __EX_VARIABLE__.serverScript()
this.ActionTaskServiceFactory = __EX_VARIABLE__.serverScript()
this.GameSessionFactory = __EX_VARIABLE__.serverScript()
this.WorldAdapterFactory = __EX_VARIABLE__.serverScript()
this.CommandGatewayFactory = __EX_VARIABLE__.serverScript()
this.CookingServiceFactory = __EX_VARIABLE__.serverScript()
this.ServingServiceFactory = __EX_VARIABLE__.serverScript()
this.InventoryServiceFactory = __EX_VARIABLE__.serverScript()
this.SupplyA = __EX_VARIABLE__.worldEntity()
this.SupplyB = __EX_VARIABLE__.worldEntity()
this.Prep = __EX_VARIABLE__.worldEntity()
this.Stove = __EX_VARIABLE__.worldEntity()
this.Plate = __EX_VARIABLE__.worldEntity()
this.PassNorth = __EX_VARIABLE__.worldEntity()
this.PassSouth = __EX_VARIABLE__.worldEntity()
this.Table1 = __EX_VARIABLE__.worldEntity()
this.Table2 = __EX_VARIABLE__.worldEntity()
this.Table3 = __EX_VARIABLE__.worldEntity()
this.Table4 = __EX_VARIABLE__.worldEntity()
this.Wash = __EX_VARIABLE__.worldEntity()
this.Trash = __EX_VARIABLE__.worldEntity()
this.Chair1 = __EX_VARIABLE__.worldEntity()
this.Chair2 = __EX_VARIABLE__.worldEntity()
this.Chair3 = __EX_VARIABLE__.worldEntity()
this.Chair4 = __EX_VARIABLE__.worldEntity()
-- Edit this Scene setting per recipe; rates are frozen for the current session.
this.RecipeGoldJson = __EX_VARIABLE__.string('{"VegetableSoup":100}')
    :group("Mission rewards")
    :tooltip('Optional recipe gold overrides. Other menus use RecipeData prices. Applies on next session.')
-- Append only: preserve all existing serialized exposed-reference positions.
this.RecipeDataFactory = __EX_VARIABLE__.serverScript()
this.StageDataFactory = __EX_VARIABLE__.serverScript()
this.StageId = __EX_VARIABLE__.string("1"):group("Stage"):tooltip("1..6. Applies on next session.")
this.StageVariant = __EX_VARIABLE__.string(""):group("Stage"):tooltip("Stage 6: empty or Burger.")
-- Additional physical ingredient displays, appended for serialized compatibility.
this.SupplyC = __EX_VARIABLE__.worldEntity()
this.SupplyD = __EX_VARIABLE__.worldEntity()
this.SupplyE = __EX_VARIABLE__.worldEntity()
this.SupplyF = __EX_VARIABLE__.worldEntity()
this.SupplyG = __EX_VARIABLE__.worldEntity()
this.OrderSchedulerFactory = __EX_VARIABLE__.serverScript()
this.CustomerBehaviorFactory = __EX_VARIABLE__.serverScript()
-- Scene preview positions define supply locations on the next session.
this.SupplyLayoutRoot = __EX_VARIABLE__.worldEntity()
this.CustomerEntrance = __EX_VARIABLE__.worldEntity():group("Customers")
this.CustomerInterval = __EX_VARIABLE__.float(30):group("Customers")
this.CustomerPatience = __EX_VARIABLE__.float(90):group("Customers")
this.CustomerTimeoutGold = __EX_VARIABLE__.int(30):group("Customers")
-- Append portal bindings without changing existing serialized reference slots.
this.VillageLevel = __EX_VARIABLE__.worldEntity()
this.KitchenExit = __EX_VARIABLE__.worldEntity()
this.KitchenArrival = __EX_VARIABLE__.worldEntity()
this.VillageEntry = __EX_VARIABLE__.worldEntity()
this.VillageArrival = __EX_VARIABLE__.worldEntity()
---@type table|nil
local d = nil
local connections, users, heartbeats = {}, {}, {}
local pulse, elapsed = 0, 0
local joinQueue, seenConnections, characterSubscriptions = {}, {}, {}
local joinEvent = nil
local reconcilePlayers = nil
local countdownDeadline = nil
local countdownCharacters = {}
local function onPlayerJoin(player)
    if not player or seenConnections[player.id] then return end
    seenConnections[player.id] = true
    joinQueue[#joinQueue + 1] = player
    if reconcilePlayers then reconcilePlayers() end
end
function this.OnAwake()
    json = require("cjson")
    local service = this.serviceApi.playerService
    joinEvent = service.OnPlayerJoin
    joinEvent:AddListener(onPlayerJoin)
    -- A sole existing player has an unambiguous position in the join order.
    -- Multiple pre-existing players have no documented historical ordering.
    local existing = service:GetPlayers()
    if #existing == 1 then onPlayerJoin(existing[1]) end
end
function this.OnDestroy()
    if joinEvent then joinEvent:RemoveListener(onPlayerJoin) end
    for _, subscription in pairs(characterSubscriptions) do
        subscription.event:RemoveListener(subscription.listener)
    end
end
local stationDefs = {
    {"SupplyA", "재료 진열대 A", "Supply"},
    {"SupplyB", "재료 진열대 B", "Supply"},
    {"SupplyC", "재료 진열대 C", "Supply"},
    {"SupplyD", "재료 진열대 D", "Supply"},
    {"SupplyE", "재료 진열대 E", "Supply"},
    {"SupplyF", "재료 진열대 F", "Supply"},
    {"SupplyG", "재료 진열대 G", "Supply"},
    {"Prep", "손질대", "Prep"},
    {"Stove", "화구", "Cook"},
    {"Plate", "플레이팅", "Plate"},
    {"PassNorth", "북쪽 인계대", "Pass"},
    {"PassSouth", "남쪽 인계대", "Pass"},
    {"Table1", "식탁 1", "Table"},
    {"Table2", "식탁 2", "Table"},
    {"Table3", "식탁 3", "Table"},
    {"Table4", "식탁 4 (일반 주문)", "Table"},
    {"Wash", "설거지대", "Wash"},
    {"Trash", "폐기통", "Trash"},
    {"Chair1", "좌석 1", "Observe"},
    {"Chair2", "좌석 2", "Observe"},
    {"Chair3", "좌석 3", "Observe"},
    {"Chair4", "좌석 4", "Observe"},
}
local function playerObject(id)
    for _, p in ipairs(this.serviceApi.playerService:GetPlayers()) do
        if connections[id] == p.id then return p end
    end
    return nil
end
-- Roles and physical level membership are server-owned, separately for each player.
---@type table<string, sg.Character>
local placedCharacters = {}
local playerLevels, portalReadyAt, portalArmed = {}, {}, {}
local function atDoor(position, door, margin)
    if door == nil then return false end
    local point = door.position
    local padding = margin or 0
    return math.abs(position.x-point.x)<=1.2+padding and math.abs(position.z-point.z)<=.9+padding
        and math.abs(position.y-point.y)<=1.4
end
local function keepPlayersInPlayArea()
    local villageOrigin = this.VillageLevel and this.VillageLevel.position
    if not d or not villageOrigin or not this.KitchenExit or not this.KitchenArrival
        or not this.VillageEntry or not this.VillageArrival then return end
    local state = d.StateStore.Read()
    local canTravel = state.phase=="Lobby" or (state.phase=="Running" and not d.GameClock.IsClosed())
    for id, participant in pairs(state.participants) do
        local player = playerObject(id)
        local character = player and player.character
        if character == nil then
            placedCharacters[id], playerLevels[id], portalReadyAt[id], portalArmed[id] = nil, nil, nil, nil
        elseif participant.role == "P1" or participant.role == "P2" then
            local position = character.position
            local x, y, z = position.x, position.y, position.z
            local needsSpawn = placedCharacters[id] ~= character
            local level = needsSpawn and "Restaurant" or (playerLevels[id] or "Restaurant")
            local nextLevel, arrival = level, nil
            local door = level=="Village" and this.VillageEntry or this.KitchenExit
            -- Arrival is on the doorway. Leave its padded area before entering it again.
            -- A time delay alone would send an idle player straight back after one second.
            if not needsSpawn and not atDoor(position, door, .25) then portalArmed[id] = true end
            if needsSpawn then
                x, y, z = participant.role=="P1" and -8 or -1, .2, participant.role=="P1" and -6.5 or 10
            elseif y < -1 then
                arrival = level=="Village" and this.VillageArrival or this.KitchenArrival
            elseif canTravel and portalArmed[id] and elapsed >= (portalReadyAt[id] or 0) then
                if atDoor(position, door) then
                    nextLevel = level=="Village" and "Restaurant" or "Village"
                    arrival = nextLevel=="Village" and this.VillageArrival or this.KitchenArrival
                end
            end
            if arrival then
                local point = arrival.position
                x, y, z = point.x, point.y, point.z
            elseif not needsSpawn then
                if level=="Village" then
                    local origin = villageOrigin
                    x = math.max(origin.x-40, math.min(origin.x+40, x))
                    z = math.max(origin.z-12.6, math.min(origin.z+62, z))
                else
                    x = math.max(-17.2, math.min(17.2, x))
                    z = math.max(-12.6, math.min(14.5, z))
                end
                y = math.min(2.5, y)
            end
            if needsSpawn or arrival or x~=position.x or y~=position.y or z~=position.z then
                -- Commit membership/cooldown only after the server accepts Teleport.
                local accepted = character:Teleport(sg.Vector3.New(x,y,z), arrival and arrival.rotation or character.rotation)
                if accepted then
                    placedCharacters[id], playerLevels[id] = character, nextLevel
                    if needsSpawn or arrival then
                        portalReadyAt[id], portalArmed[id] = elapsed+1, false
                    end
                end
            end
        end
    end
    -- Existing task validation cancels work out of range on this same update.
    -- Independent stove heating continues; carried items and the session are retained.
end
local function reach(id, targetId, range)
    local p = playerObject(id)
    local target = this[targetId]
    if target == nil then local other = playerObject(targetId); target = other and other.character end
    if p == nil or p.character == nil or target == nil then return false, "WORLD_NOT_READY" end
    local a, b = p.character.position, target.position
    local station=d and d.StateStore.Read().stations[targetId]
    local radius = station and station.kind=="Supply" and .7 or (this[targetId] and 1.35 or 0)
    return (a.x-b.x)^2 + (a.z-b.z)^2 <= (range+radius)^2 and math.abs(a.y-b.y) < 3, "OUT_OF_RANGE"
end
local function response(ok, reason, taskId)
    return {status = ok and (taskId and "Started" or "Completed") or "Rejected",
        reason = type(reason) == "string" and reason or "", taskId = taskId}
end
local function abort(reason)
    if not d then return end
    local state = d.StateStore.Read()
    if state.phase == "TechnicalAbort" or state.phase == "Closed" then return end
    for _, task in pairs(state.tasks) do
        if task.state=="Running" then d.ActionTaskService.Cancel(task.participantId,task.epoch,task.id) end
    end
    d.GameClock.SetRunning(false)
    d.StateStore.Commit(nil, function(s)
        s.phase = "TechnicalAbort"; s.metadata.notice = reason
        for _, p in pairs(s.participants) do p.epoch = p.epoch + 1; d.StateStore.Bump(p) end
        return true
    end)
end
-- Pure server-side completion hook, called inside ServingService's atomic commit.
-- The same food cannot complete/reward a service mission twice.
---@param state table
---@param food table
---@param order table
---@return boolean, string|nil
local function completeServiceMission(state,food,order)
    local accepted,why=d.CustomerBehavior.Served(state,order)
    if not accepted then return false,why end
    if not food.handedOff then return true end
    local rewards=state.metadata.recipeGold
    local amount=rewards and rewards[food.recipeId]
    if type(amount)~="number" or amount~=amount or amount<0 or amount>1000000 or amount%1~=0 then
        return false,"RECIPE_REWARD_NOT_CONFIGURED"
    end
    local rewardId=state.sessionId..":service:"..food.id
    local ledger=state.metadata.serviceMissionRewards
    if ledger[rewardId] then return false,"MISSION_ALREADY_REWARDED" end
    ledger[rewardId]={id=rewardId,itemId=food.id,recipeId=food.recipeId,orderId=order.id,
        gold=amount,completedAt=order.servedAt}
    state.metadata.gold=state.metadata.gold+amount
    state.metadata.completedServiceMissions=state.metadata.completedServiceMissions+1
    state.metadata.lastMissionReward={id=rewardId,gold=amount,recipeId=food.recipeId}
    return true
end
local rewardConfigErrorLogged=false
---@return table|nil
local function readRecipeGold()
    local ok,values=pcall(json.decode,this.RecipeGoldJson)
    local valid=ok and type(values)=="table"
    if valid then
        for recipeId,amount in pairs(values) do
            if type(recipeId)~="string" or recipeId=="" or type(amount)~="number"
                or amount~=amount or amount<0 or amount>1000000 or amount%1~=0 then valid=false; break end
        end
    end
    if not valid then
        if not rewardConfigErrorLogged then
            this.scriptObject:Log("RecipeGoldJson must map recipe IDs to integer gold (0..1000000).")
            rewardConfigErrorLogged=true
        end
        return nil
    end
    return values
end
local initializationError=nil
local function initialize()
    if d then return true end
    if initializationError then return false end
    local registry={Adapters={canReach=reach},Role="Server"}
    for _,name in ipairs({"FrameworkSupport","GameClock","StateStore","CommandLedger","ActionPolicy","ActionTaskService","GameSession","WorldAdapter","CommandGateway","RecipeData","StageData","CookingService","ServingService","InventoryService","CustomerBehavior","OrderScheduler"}) do
        local ref=this[name.."Factory"];local factory=ref and ref:GetLua()
        if not factory or not factory.Create then return false end
        registry[name]=factory.Create(registry)
    end
    local stage,stageError=registry.StageData.Get(tonumber(this.StageId),this.StageVariant)
    local function fail(reason)
        initializationError=reason or "STAGE_CONFIGURATION_INVALID"
        this.scriptObject:Log("Kitchen configuration: "..initializationError);d=nil
        return false
    end
    if not stage then return fail(stageError) end
    if not this.CustomerEntrance then return fail("CUSTOMER_ENTRANCE_REQUIRED") end
    if not this.VillageLevel or not this.KitchenExit or not this.KitchenArrival
        or not this.VillageEntry or not this.VillageArrival then return fail("LEVEL_PORTALS_REQUIRED") end
    -- A Scene may omit pass counters; plating remains the shared pickup point.
    local deliveryRoutes={}
    for _,key in ipairs(stage.deliveryRoutes) do
        if this[key] then
            deliveryRoutes[#deliveryRoutes+1]=key
        else
            local removed=stage.stations[key]
            for _,operation in ipairs(removed.operations) do
                stage.stations.Plate.operations[#stage.stations.Plate.operations+1]=operation
            end
            stage.stations[key]=nil
        end
    end
    if #deliveryRoutes==0 then deliveryRoutes[1]="Plate" end
    stage.deliveryRoutes=deliveryRoutes
    local flow=stage.customerFlow
    flow.arrivalInterval=this.CustomerInterval;flow.patienceSeconds=this.CustomerPatience
    flow.timeoutGoldPenalty=this.CustomerTimeoutGold
    if type(flow.arrivalInterval)~="number" or flow.arrivalInterval~=flow.arrivalInterval or flow.arrivalInterval<1 or flow.arrivalInterval>50 then return fail("CUSTOMER_INTERVAL_MUST_BE_1_TO_50") end
    for i=1,6 do flow.schedule[i]=10+(i-1)*flow.arrivalInterval end
    local prices=readRecipeGold();if not prices then return fail("INVALID_RECIPE_REWARD") end
    registry.Adapters.buildScheduledOrder=registry.CustomerBehavior.BuildOrder
    registry.Adapters.onOrderIssued=registry.CustomerBehavior.Arrived
    registry.Adapters.onOrderExpired=registry.CustomerBehavior.Expired
    -- Preview meshes are hidden by the Client; consume their Scene poses before building the snapshot.
    local previewSlots={SupplyA="crate_carrots",SupplyB="crate_steak",SupplyC="crate_buns"}
    for _,key in ipairs({"SupplyA","SupplyB","SupplyC","SupplyD","SupplyE","SupplyF","SupplyG"}) do
        local target=this[key]
        if target then
            ---@type sg.WorldEntity|nil
            local anchor=this.SupplyLayoutRoot and this.SupplyLayoutRoot:Find(previewSlots[key] or ("HF_Display_"..key))
            if anchor then
                local pose=anchor.position
                -- Crate meshes sit 0.04m above the pickup/collision origin.
                target:SetTransform(sg.Vector3.New(pose.x,pose.y-.04,pose.z),target.rotation)
            end
            target:SetActive(stage.supplies[key]~=nil)
        end
    end
    -- Migrate the old Scene reward override without making the old soup ID a menu.
    if prices.VegetableSoup and not prices.ForestStew then prices.ForestStew=prices.VegetableSoup end
    registry.GameSession.Initialize("kitchen:"..tostring({}))
    local ok,why=registry.StateStore.Commit(nil,function(s)
        s.metadata.mode="NormalServiceTest";s.metadata.served=0
        s.metadata.gold=0;s.metadata.completedServiceMissions=0;s.metadata.serviceMissionRewards={}
        s.metadata.orderPenalties={}
        local entrance=this.CustomerEntrance.position
        s.metadata.customerEntrance={x=entrance.x,y=entrance.y,z=entrance.z}
        for _,spec in ipairs(stationDefs) do
            if (spec[3]~="Supply" or stage.supplies[spec[1]]) and (spec[3]~="Pass" or stage.stations[spec[1]]) then
                local ref=this[spec[1]]
                if not ref then return false,"STATION_REFERENCE_MISSING:"..spec[1] end
                local p=ref.position
                s.stations[spec[1]]={id=spec[1],label=spec[2],kind=spec[3],version=1,x=p.x,y=p.y,z=p.z,range=spec[3]=="Supply" and 2.1 or 2.75}
            end
        end
        for i=1,4 do
            local chair=this["Chair"..i]
            if not chair then return false,"CUSTOMER_CHAIR_REQUIRED" end
            local seat=chair.position
            s.stations["Table"..i].customerSeat={x=seat.x,y=seat.y,z=seat.z}
            s.stations["Table"..i].customerYaw=chair.eulerAngles.y
        end
        return true
    end)
    if not ok then return fail(why) end
    ok,why=registry.CookingService.Configure(stage,registry.RecipeData.Builtins(),prices)
    if not ok then return fail(why) end
    d=registry;d.SessionRecovery={Abort=abort};d.CompleteServiceMission=completeServiceMission
    d.CookingService.RegisterRecipe({id="Wash",consumptionPolicy="TransformOnComplete",cancellationPolicy="PreserveInputAndProgress"},{
        validate=function(s,t)
            local p,item,station=s.participants[t.participantId],s.items[t.itemId],s.stations[t.stationId]
            if not p or not p.connected or not item or not station or p.slots[1] or item.ownerId
                or station.itemId~=item.id or item.location~=station.id or item.quality~="Dirty" then return false,"WRONG_INGREDIENT" end
            return reach(t.participantId,t.stationId,1.4)
        end,
        complete=function(s,t)
            local item=s.items[t.itemId];local okOrder,reason=d.CookingService.NextOrder(s,item.orderId)
            if not okOrder then return false,reason end
            item.quality="Clean";item.location="Consumed";item.ownerId=nil;item.slot=nil;d.StateStore.Bump(item)
            local station=s.stations[t.stationId];station.itemId=nil;d.StateStore.Bump(station)
            return true
        end})
    local function hasVersion(c,collection,id)
        for _,v in ipairs(c.expectedVersions or {}) do if v.collection==collection and v.id==id then return true end end
        return false
    end
    local function groundAction(id,c)
        local state=d.StateStore.Read()
        local p=state.participants[id]
        if not p or not hasVersion(c,"participants",id) or not hasVersion(c,"items",c.itemId) then return response(false,"VERSIONS_REQUIRED") end
        local player=playerObject(id);local character=player and player.character
        if not character then return response(false,"WORLD_NOT_READY") end
        local pos=character.position
        if pos.x < -17.2 or pos.x > 17.2 or pos.z < -12.6 or pos.z > 14.2 or pos.y > .8 or pos.y < -.2 then
            return response(false,"OUTSIDE_COOKING_FLOOR")
        end
        local ok,why=d.StateStore.Commit(nil,function(s)
            local owner=s.participants[id];local food=s.items[c.itemId]
            if not food or food.missionId then return false,"INVALID_GROUND_ITEM" end
            if owner.taskId or s.locks["item:"..food.id] then return false,"RESOURCE_BUSY" end
            if c.action=="Drop" then
                if owner.slots[1]~=food.id or food.ownerId~=id or food.location~="Carried" then return false,"ITEM_NOT_OWNED" end
                -- Derive location from the authoritative character, never client coordinates.
                food.groundPosition={x=pos.x,y=0,z=pos.z}
                food.ownerId=nil;food.slot=nil;food.location="Ground"
                food.lastDepositor=nil;owner.slots[1]=nil
            elseif c.action=="Pickup" then
                if owner.slots[1] then return false,"HANDS_NOT_EMPTY" end
                local point=food.groundPosition
                if food.ownerId or food.location~="Ground" or not point then return false,"GROUND_ITEM_MISSING" end
                if (point.x-pos.x)^2+(point.z-pos.z)^2>1.6^2 then return false,"OUT_OF_RANGE" end
                owner.slots[1]=food.id;food.ownerId=id;food.slot=1;food.location="Carried";food.groundPosition=nil
            else return false,"INVALID_ACTION" end
            d.StateStore.Bump(food);d.StateStore.Bump(owner);return true
        end)
        return response(ok,why)
    end
    local function interact(id,c)
        if c.targetId=="Ground" then return groundAction(id,c) end
        local s=d.StateStore.Read();local p,station=s.participants[id],s.stations[c.targetId]
        if not station or not p or not hasVersion(c,"stations",c.targetId) or not hasVersion(c,"participants",id) then return response(false,"VERSIONS_REQUIRED") end
        local near,whyNear=reach(id,c.targetId,1.4);if not near then return response(false,whyNear) end
        if s.locks["station:"..station.id] then return response(false,"RESOURCE_BUSY") end
        local held=p.slots[1];local item=held and s.items[held]
        local placed=station.itemIds or (station.itemId and {station.itemId} or {})
        local commandItem=held
        if c.action=="Cook" then commandItem=placed[1]
        elseif c.action=="Pickup" and station.kind~="Supply" then commandItem=placed[#placed] end
        if commandItem~=c.itemId then return response(false,"ITEM_VERSION_REQUIRED") end
        for _,itemId in ipairs(placed) do if not hasVersion(c,"items",itemId) then return response(false,"ITEM_VERSION_REQUIRED") end end
        if held and (not hasVersion(c,"items",held) or s.locks["item:"..held]) then return response(false,"ITEM_VERSION_REQUIRED") end
        if station.kind=="Supply" then
            if c.action~="Pickup" then return response(false,"INVALID_ACTION") end
            local accepted,reason=d.CookingService.Supply(id,c);return response(accepted,reason)
        end
        if station.operations then
            local accepted,reason,taskId=d.CookingService.Work(id,c)
            return response(accepted,taskId and "작업 시작" or reason,taskId)
        end
        if station.kind=="Wash" and ((c.action=="Drop" and item and item.quality=="Dirty") or c.action=="Cook") then
            local accepted,result=d.CookingService.Start(id,c,"Wash",station.id,stage.washSeconds,
                c.action=="Drop" and function(draft)
                    local current,owner,food=draft.stations[station.id],draft.participants[id],draft.items[held]
                    if current.itemId or owner.slots[1]~=held or food.ownerId~=id then return false,"COUNTER_FULL" end
                    current.itemId=held;owner.slots[1]=nil;food.ownerId=nil;food.slot=nil;food.location=station.id
                    d.StateStore.Bump(current);d.StateStore.Bump(food);d.StateStore.Bump(owner)
                    return true
                end or nil)
            return response(accepted,accepted and "설거지 시작" or result,accepted and result or nil)
        end
        if station.kind=="Table" and item and c.action=="Serve" then
            if c.orderId~=station.orderId then return response(false,"INVALID_SERVICE") end
            local accepted,reason=d.ServingService.Serve(id,held,c.orderId,c.itemVersion,c.orderVersion)
            return response(accepted,reason)
        end
        if station.kind=="Observe" then return response(true,station.label) end
        local accepted,reason=d.StateStore.Commit(nil,function(draft)
            local current,owner=draft.stations[station.id],draft.participants[id]
            if current.kind=="Wash" then
                if c.action~="Pickup" or held or not current.itemId then return false,"COUNTER_EMPTY" end
                local food=draft.items[current.itemId];owner.slots[1]=food.id
                food.ownerId=id;food.slot=1;food.location="Carried";current.itemId=nil;d.StateStore.Bump(food)
            elseif current.kind=="Trash" then
                if c.action~="Drop" or not held then return false,"HANDS_EMPTY" end
                local food=draft.items[held];if food.quality=="Dirty" then return false,"WASH_DIRTY_PLATE" end
                food.ownerId=nil;food.slot=nil;food.location="Discarded";food.actionProgress=nil
                owner.slots[1]=nil;d.StateStore.Bump(food)
            elseif current.kind=="Table" then
                local order=current.orderId and draft.orders[current.orderId]
                if c.action~="Pickup" or held or not order or order.state~="Served" then return false,"NEED_READY_FOOD" end
                if not hasVersion(c,"orders",order.id) then return false,"ORDER_VERSION_REQUIRED" end
                local itemId=d.ActionTaskService.MakeId(id,c.epoch,c.commandId)..":dish"
                draft.items[itemId]={id=itemId,label="더러운 접시",quality="Dirty",tableId=order.tableId,orderId=order.id,ownerId=id,slot=1,location="Carried",version=1}
                owner.slots[1]=itemId;order.state="Washing";d.StateStore.Bump(order)
            else return false,"UNSUPPORTED_STATION" end
            d.StateStore.Bump(owner);d.StateStore.Bump(current);return true
        end)
        return response(accepted,reason)
    end
    for _,action in ipairs({"Pickup","Drop","Cook","Serve","Observe"}) do d.CommandGateway.Register(action,interact) end
    d.CommandGateway.Register("CancelTask",function(id,c)
        local accepted,reason=d.ActionTaskService.Cancel(id,c.epoch,c.taskId)
        return {status=accepted and (reason=="Completed" and "AlreadyCompleted" or "Cancelled") or "Rejected",
            reason=type(reason)=="string" and reason or "USER_CANCELLED",taskId=c.taskId}
    end)
    d.CommandGateway.Register("Transfer",function(id,c)
        local accepted,reason=d.InventoryService.Transfer(id,c.receiverId,c.itemId,c.itemVersion)
        return response(accepted,reason)
    end)
    return true
end
reconcilePlayers = function()
    if not initialize() then return end
    while #joinQueue > 0 do
        local player = joinQueue[1]
        local id = tostring(player.userId)
        if id == "" or id == "nil" then return end
        local state = d.StateStore.Read()
        local participant = state.participants[id]
        local count = 0
        for _ in pairs(state.participants) do count = count + 1 end
        if not participant and count < 2 then
            local ok = d.GameSession.Join(id, count == 0 and "P1" or "P2")
            if not ok then return end
            participant = d.StateStore.Read().participants[id]
        end
        table.remove(joinQueue, 1)
        if participant and (not connections[id] or connections[id] == player.id or playerObject(id) == nil) then
            connections[id] = player.id; users[player.id] = id; heartbeats[id] = elapsed
            local old = characterSubscriptions[id]
            if old then old.event:RemoveListener(old.listener) end
            local listener = function() keepPlayersInPlayArea() end
            local event = player.OnCharacterCreated
            event:AddListener(listener)
            characterSubscriptions[id] = {event=event, listener=listener}
            keepPlayersInPlayArea()
        end
    end
end
local function updateAutoStart()
    local state = d.StateStore.Read()
    if state.phase ~= "Lobby" then return false end
    local count, ready = 0, true
    local changed = false
    for id in pairs(state.participants) do
        count = count + 1
        local player = playerObject(id)
        local character = player and player.character
        if not character or placedCharacters[id] ~= character or elapsed - (heartbeats[id] or 0) > 8 then
            ready = false
        elseif countdownCharacters[id] ~= character then
            changed = true
        end
    end
    if count ~= 2 or not ready then
        countdownDeadline = nil; countdownCharacters = {}
    elseif not countdownDeadline or changed then
        countdownDeadline = elapsed + 5
        for id in pairs(state.participants) do countdownCharacters[id] = playerObject(id).character end
    end
    local remaining = countdownDeadline and math.max(0, math.ceil(countdownDeadline - elapsed)) or nil
    if state.metadata.startCountdown ~= remaining then
        d.StateStore.Commit(nil, function(s) s.metadata.startCountdown = remaining; return true end)
    end
    if countdownDeadline and elapsed >= countdownDeadline then
        for id in pairs(state.participants) do d.GameSession.SetReady(id, true) end
        local started = d.GameSession.Start()
        if started then countdownDeadline = nil; return true end
    end
    return false
end
local function send(id, result, hello)
    local state=d.StateStore.Read()
    local p=state.participants[id]
    if not p or not connections[id] or not this.Client then return end
    local served=0
    for _, item in pairs(state.items) do if item.quality=="Ready" and item.location=="Consumed" then served=served+1 end end
    state.metadata.served=served
    -- Account IDs stay authoritative; rendering resolves the current connection ID.
    -- Include a pose fallback while a remote Character is not available on a client.
    state.metadata.actorViews={}
    for actorId in pairs(state.participants) do
        local player=playerObject(actorId);local character=player and player.character
        if player then
            local view={connectionId=player.id,level=playerLevels[actorId] or "Restaurant"}
            if character then
                local position,forward,rotation=character.position,character.forward,character.rotation
                view.position={x=position.x,y=position.y,z=position.z}
                view.forward={x=forward.x,y=forward.y,z=forward.z}
                view.rotation={x=rotation.x,y=rotation.y,z=rotation.z,w=rotation.w}
            end
            state.metadata.actorViews[actorId]=view
        end
    end
    state.epoch=p.epoch; state.participantId=id
    this.scriptObject:CallOwner(this.Client,connections[id],hello and "Welcome" or "Snapshot",json.encode(state),json.encode(result or {}))
end
__SERVER_CALL__(this)
function this.Hello()
    if not initialize() or not this.callerPlayer then return end
    local player=this.callerPlayer
    local id=tostring(player.userId)
    if id=="" or id=="nil" then return end
    reconcilePlayers()
    if users[player.id] ~= id or connections[id] ~= player.id then return end
    heartbeats[id] = elapsed
    keepPlayersInPlayArea()
    send(id,nil,true)
end
__SERVER_CALL__(this,sg.Type.string)
function this.Command(payload)
    if not d or not this.callerPlayer then return end
    local id=users[this.callerPlayer.id]
    if not id or id~=tostring(this.callerPlayer.userId) or #payload>16384 then return end
    heartbeats[id]=elapsed
    local ok,c=pcall(json.decode,payload)
    if not ok or type(c)~="table" then return end
    local before=d.StateStore.Read()
    local duplicate=d.CommandLedger.Lookup(c,id)~=nil
    local result=d.CommandGateway.Handle(id,c)
    local after=d.StateStore.Read()
    local slots={}
    for _,participant in pairs(after.participants) do
        local food=after.items[participant.slots[1]]
        slots[#slots+1]=participant.role..":"..(food and food.quality or "Empty")
    end
    table.sort(slots)
    local itemCount,lockCount=0,0
    for _ in pairs(after.items) do itemCount=itemCount+1 end
    for _ in pairs(after.locks) do lockCount=lockCount+1 end
    this.scriptObject:Log("[HF EXCEPTION SERVER] "..after.participants[id].role.." #"..tostring(c.commandId).." "..tostring(c.action)
        .." duplicate="..tostring(duplicate).." "..tostring(result.status).." "..tostring(result.reason or "")
        .." revision="..before.revision.."->"..after.revision.." items="..itemCount.." locks="..lockCount
        .." "..table.concat(slots,",").." gold="..tostring(after.metadata.gold))
    send(id,result,false)
    for otherId in pairs(connections) do if otherId~=id then send(otherId,nil,false) end end
end
__SERVER_CALL__(this)
function this.Poll()
    if not d or not this.callerPlayer then return end
    local id=users[this.callerPlayer.id]
    if not id or id~=tostring(this.callerPlayer.userId) then return end
    heartbeats[id]=elapsed
    send(id,nil,false)
end
---@param dt number
function this.OnUpdate(dt)
    elapsed=elapsed+dt
    if not initialize() then return end
    reconcilePlayers()
    keepPlayersInPlayArea()
    local startedNow = updateAutoStart()
    pulse=pulse+dt
    local s=d.StateStore.Read()
    if s.phase=="Running" and not startedNow then
        for id in pairs(s.participants) do
            if playerObject(id)==nil or elapsed-(heartbeats[id] or 0)>8 then abort("연결 중단: 상태 보존 복귀는 아직 검증되지 않아 무패널티 중단"); return end
        end
        -- Process deadlines before closing even when one update spans the boundary.
        local endTime=math.min(d.GameClock.Duration(),d.GameClock.Now()+dt)
        local function tickServices()
            d.ActionTaskService.Tick()
            d.OrderScheduler.Expire()
            d.CustomerBehavior.Tick()
            local ok,why=d.OrderScheduler.Tick()
            if not ok then abort("주문 시스템 오류: "..tostring(why));return false end
            return true
        end
        if not tickServices() then return end
        while d.GameClock.Now()<endTime do
            local deadline=endTime
            for _,task in pairs(d.StateStore.Read().tasks) do
                if task.state=="Running" and task.finishAt>d.GameClock.Now() then deadline=math.min(deadline,task.finishAt) end
            end
            local orderAt=d.OrderScheduler.NextDeadline()
            local customerAt=d.CustomerBehavior.NextDeadline()
            if orderAt then deadline=math.min(deadline,orderAt) end
            if customerAt then deadline=math.min(deadline,customerAt) end
            d.GameClock.Advance(deadline-d.GameClock.Now())
            if not tickServices() then return end
        end

        if d.GameClock.IsClosed() then
            for _,task in pairs(s.tasks) do
                if task.state=="Running" then d.ActionTaskService.Cancel(task.participantId,task.epoch,task.id) end
            end
            d.StateStore.Commit(nil,function(state) state.phase="Closed"; state.stageTime=d.GameClock.Duration(); state.metadata.notice="영업 마감 · 이번 판 미션 골드 "..tostring(state.metadata.gold).." G"; return true end)
        elseif pulse>=0.2 then
            d.StateStore.Commit(nil,function(state) state.stageTime=d.GameClock.Now(); return true end)
        end
    end
    if pulse>=0.2 then
        pulse=0
        for id in pairs(connections) do send(id,nil,false) end
    end
end
