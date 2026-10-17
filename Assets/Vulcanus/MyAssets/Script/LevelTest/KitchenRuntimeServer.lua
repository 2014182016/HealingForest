-- Server-authoritative service missions with per-recipe, session-only team gold.
-- Factories execute locally on the server; all UI/input arrives through authenticated RPC.
-- Recipe policy: preserve the same ingredient on cancellation; transform only on completion.
---@class KitchenRuntimeServer: MetaTables
---@type KitchenRuntimeServer: MetaTables
local this = __CREATOR__.new()
local json = require("cjson")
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
    :tooltip('Recipe ID to non-negative integer gold, e.g. {"VegetableSoup":100}. Applies on next session.')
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
    {"SupplyA", "재료통 A", "Supply"},
    {"SupplyB", "재료통 B", "Supply"},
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
-- Roles are assigned by GameSession, never by GetPlayers() ordering.
-- Reapply only when the Character instance changes; repeated Hello keeps position.
---@type table<string, sg.Character>
local placedCharacters = {}
local function keepPlayersInPlayArea()
    local state = d.StateStore.Read()
    for id, participant in pairs(state.participants) do
        local player = playerObject(id)
        local character = player and player.character
        if character == nil then
            placedCharacters[id] = nil
        elseif participant.role == "P1" or participant.role == "P2" then
            local position = character.position
            local x, y, z = position.x, position.y, position.z
            local needsSpawn = placedCharacters[id] ~= character
            if needsSpawn or y < -1 then
                x, y, z = participant.role == "P1" and -6.7 or 6.7, 0.2, 0
            else
                -- Match the rectangular fence, inset by one unit.
                z = math.max(-7.2, math.min(8.8, z))
                local halfWidth = 13.2
                x = math.max(-halfWidth, math.min(halfWidth, x))
                y = math.min(2.5, y)
            end
            if needsSpawn or x ~= position.x or y ~= position.y or z ~= position.z then
                if character:Teleport(sg.Vector3.New(x, y, z)) then
                    placedCharacters[id] = character
                end
            end
        end
    end
end
local function reach(id, targetId, range)
    local p = playerObject(id)
    local target = this[targetId]
    if target == nil then local other = playerObject(targetId); target = other and other.character end
    if p == nil or p.character == nil or target == nil then return false, "WORLD_NOT_READY" end
    local a, b = p.character.position, target.position
    local radius = this[targetId] and 1.35 or 0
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
    for id, p in pairs(state.participants) do
        if p.taskId then d.ActionTaskService.Cancel(id, p.epoch, p.taskId) end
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
    local valid=ok and type(values)=="table" and type(values.VegetableSoup)=="number"
    if valid then
        for recipeId,amount in pairs(values) do
            if type(recipeId)~="string" or recipeId=="" or type(amount)~="number"
                or amount~=amount or amount<0 or amount>1000000 or amount%1~=0 then valid=false; break end
        end
    end
    if not valid then
        if not rewardConfigErrorLogged then
            this.scriptObject:Log("RecipeGoldJson must map recipe IDs to integer gold (0..1000000), including VegetableSoup.")
            rewardConfigErrorLogged=true
        end
        return nil
    end
    return values
end
local function initialize()
    if d then return true end
    local recipeGold=readRecipeGold()
    if not recipeGold then return false end
    local registry = {Adapters = {canReach = reach}, Role = "Server"}
    for _, name in ipairs({"FrameworkSupport","GameClock","StateStore","CommandLedger","ActionPolicy","ActionTaskService","GameSession","WorldAdapter","CommandGateway","CookingService","ServingService","InventoryService"}) do
        local ref = this[name .. "Factory"]
        local factory = ref and ref:GetLua()
        if not factory or not factory.Create then return false end
        registry[name] = factory.Create(registry)
    end
    d = registry
    d.SessionRecovery = {Abort = abort}
    d.CompleteServiceMission = completeServiceMission
    d.GameSession.Initialize("kitchen:" .. tostring({}))
    d.StateStore.Commit(nil, function(s)
        s.metadata.mode = "NormalServiceTest"; s.metadata.served = 0
        s.metadata.recipeGold=recipeGold; s.metadata.serviceRecipeId="VegetableSoup"
        s.metadata.gold=0; s.metadata.completedServiceMissions=0; s.metadata.serviceMissionRewards={}
        for _, spec in ipairs(stationDefs) do
            local ref = this[spec[1]]
            if ref == nil then return false, "STATION_REFERENCE_MISSING" end
            local p = ref.position
            s.stations[spec[1]] = {id=spec[1], label=spec[2], kind=spec[3], version=1,
                x=p.x, y=p.y, z=p.z, range=2.75}
            if spec[3] == "Table" then
                s.orders[spec[1]] = {id=spec[1], tableId=spec[1], recipeId="VegetableSoup",
                    state="Active", deadline=300, version=1}
            end
        end
        return true
    end)
    local transitions = {Prep={"Raw","Chopped",2}, Cook={"Chopped","Cooked",4}, Plate={"Cooked","Ready",1}, Wash={"Dirty","Clean",2}}
    for kind, spec in pairs(transitions) do
        local inputQuality, outputQuality = spec[1], spec[2]
        d.CookingService.RegisterRecipe({id=kind, consumptionPolicy="TransformOnComplete",
            cancellationPolicy="PreserveInputAndProgress"}, {
            validate=function(s,t)
                local p, item, station = s.participants[t.participantId], s.items[t.itemId], s.stations[t.stationId]
                if not p or not p.connected or not item or not station then return false,"RESOURCE_MISSING" end
                if p.slots[1] ~= nil or item.ownerId ~= nil or station.itemId ~= item.id or item.location ~= t.stationId or item.quality ~= inputQuality then return false,"WRONG_INGREDIENT" end
                -- Stove heat continues at any distance; interact checks reach before starting.
                if t.recipeId == "Cook" and station.kind == "Cook" then return true end
                return reach(t.participantId,t.stationId,1.4)
            end,
            complete=function(s,t)
                local item = s.items[t.itemId]
                item.quality=outputQuality; d.StateStore.Bump(item)
                if outputQuality == "Clean" then
                    local order=s.orders[item.tableId]
                    if order then order.state="Active"; d.StateStore.Bump(order) end
                    local station=s.stations[t.stationId]
                    station.itemId=nil; d.StateStore.Bump(station)
                    item.ownerId=nil; item.slot=nil; item.location="Consumed"
                end
                return true
            end
        })
    end
    local function hasVersion(c, collection, id)
        for _, v in ipairs(c.expectedVersions or {}) do if v.collection==collection and v.id==id then return true end end
        return false
    end
    local function interact(id,c)
        local s=d.StateStore.Read()
        local p, station=s.participants[id], s.stations[c.targetId]
        if not station or not hasVersion(c,"stations",c.targetId) or not hasVersion(c,"participants",id) then return response(false,"VERSIONS_REQUIRED") end
        local near, why=reach(id,c.targetId,1.4)
        if not near then return response(false,why) end
        local held=p.slots[1]
        local item=held and s.items[held]
        local commandItem=c.action=="Cook" and station.itemId or held
        if commandItem ~= c.itemId or (commandItem and not hasVersion(c,"items",commandItem)) then return response(false,"ITEM_VERSION_REQUIRED") end
        if d.StateStore.Read().locks["station:"..c.targetId] then return response(false,"RESOURCE_BUSY") end
        if transitions[station.kind] and c.action=="Drop" and item and item.quality==transitions[station.kind][1] then
            local spec=transitions[station.kind]
            local ok,result=d.CookingService.Start(id,c,station.kind,c.targetId,spec[3],function(state)
                local current,owner,food=state.stations[c.targetId],state.participants[id],state.items[held]
                if current.itemId then return false,"COUNTER_FULL" end
                if owner.slots[1]~=held or food.ownerId~=id then return false,"ITEM_VERSION_REQUIRED" end
                current.itemId=held; owner.slots[1]=nil
                food.ownerId=nil; food.slot=nil; food.location=c.targetId
                d.StateStore.Bump(current); d.StateStore.Bump(food)
                return true
            end)
            return response(ok,ok and "작업 시작" or result,ok and result or nil)
        end
        if transitions[station.kind] and c.action=="Cook" then
            local spec=transitions[station.kind]
            local ingredient=station.itemId and s.items[station.itemId]
            if held or not ingredient or ingredient.quality~=spec[1] or ingredient.ownerId~=nil or ingredient.location~=station.id then return response(false,"WRONG_INGREDIENT") end
            local ok, result=d.CookingService.Start(id,c,station.kind,c.targetId,spec[3])
            return response(ok,ok and "작업 시작" or result,ok and result or nil)
        end
        if station.kind=="Table" and item and item.quality=="Ready" then
            if c.action~="Serve" or c.orderId~=c.targetId then return response(false,"INVALID_SERVICE") end
            local ok,reason=d.ServingService.Serve(id,held,c.orderId,c.itemVersion,c.orderVersion)
            return response(ok,reason)
        end
        if station.kind=="Observe" then return response(true,station.label.." · 일반 주문은 식탁에서 서빙") end
        local ok,reason=d.StateStore.Commit(nil,function(state)
            local current=state.stations[c.targetId]
            local owner=state.participants[id]
            if current.kind=="Supply" then
                if c.action~="Pickup" or held then return false,"HANDS_FULL" end
                local itemId=id..":"..c.epoch..":"..c.commandId
                state.items[itemId]={id=itemId,recipeId="VegetableSoup",quality="Raw",ownerId=id,slot=1,location="Carried",version=1}
                owner.slots[1]=itemId
            elseif current.kind=="Pass" or transitions[current.kind] then
                if held then
                    if c.action~="Drop" or current.itemId then return false,"COUNTER_FULL" end
                    local food=state.items[held]
                    current.itemId=held; food.ownerId=nil; food.slot=nil; food.location=c.targetId
                    if current.kind=="Pass" then food.lastDepositor=id end -- Only handoff counters establish cooperative provenance.
                    owner.slots[1]=nil; d.StateStore.Bump(food)
                else
                    if c.action~="Pickup" or not current.itemId then return false,"COUNTER_EMPTY" end
                    local food=state.items[current.itemId]
                    if not hasVersion(c,"items",food.id) then return false,"ITEM_VERSION_REQUIRED" end
                    if current.kind=="Pass" and food.quality=="Ready" and food.lastDepositor and food.lastDepositor~=id then food.handedOff=true end
                    owner.slots[1]=food.id; food.ownerId=id; food.slot=1; food.location="Carried"
                    current.itemId=nil; d.StateStore.Bump(food)
                end
            elseif current.kind=="Trash" then
                if c.action~="Drop" or not held then return false,"HANDS_EMPTY" end
                local food=state.items[held]
                if food.quality=="Dirty" then return false,"WASH_DIRTY_PLATE" end
                food.ownerId=nil; food.slot=nil; food.location="Discarded"
                owner.slots[1]=nil; d.StateStore.Bump(food)
            elseif current.kind=="Table" then
                local order=state.orders[c.targetId]
                if c.action~="Pickup" or held or order.state~="Served" then return false,"NEED_READY_FOOD" end
                if not hasVersion(c,"orders",order.id) then return false,"ORDER_VERSION_REQUIRED" end
                local itemId=id..":"..c.epoch..":"..c.commandId
                state.items[itemId]={id=itemId,quality="Dirty",tableId=order.id,ownerId=id,slot=1,location="Carried",version=1}
                owner.slots[1]=itemId; order.state="Washing"; d.StateStore.Bump(order)
            else return false,"UNSUPPORTED_STATION" end
            d.StateStore.Bump(owner); d.StateStore.Bump(current)
            return true
        end)
        return response(ok,reason)
    end
    for _, action in ipairs({"Pickup","Drop","Cook","Serve","Observe"}) do d.CommandGateway.Register(action,interact) end
    d.CommandGateway.Register("CancelTask",function(id,c)
        local ok,reason=d.ActionTaskService.Cancel(id,c.epoch,c.taskId)
        return {status=ok and (reason=="Completed" and "AlreadyCompleted" or "Cancelled") or "Rejected",reason=type(reason)=="string" and reason or "USER_CANCELLED",taskId=c.taskId}
    end)
    d.CommandGateway.Register("Transfer",function(id,c)
        local ok,reason=d.InventoryService.Transfer(id,c.receiverId,c.itemId,c.itemVersion)
        return response(ok,reason)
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
        d.GameClock.Advance(dt); d.ActionTaskService.Tick()
        if d.GameClock.IsClosed() then
            for id,p in pairs(s.participants) do if p.taskId then d.ActionTaskService.Cancel(id,p.epoch,p.taskId) end end
            d.StateStore.Commit(nil,function(state) state.phase="Closed"; state.stageTime=300; state.metadata.notice="영업 마감 · 이번 판 미션 골드 "..tostring(state.metadata.gold).." G"; return true end)
        elseif pulse>=0.2 then
            d.StateStore.Commit(nil,function(state) state.stageTime=d.GameClock.Now(); return true end)
        end
    end
    if pulse>=0.2 then
        pulse=0
        for id in pairs(connections) do send(id,nil,false) end
    end
end
