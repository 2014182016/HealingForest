-- Client presentation and authenticated command transport for the normal-service test level.
---@class KitchenRuntimeClient: MetaTables
---@type KitchenRuntimeClient: MetaTables
local this = __CREATOR__.new()
local json = nil
this.Server = __EX_VARIABLE__.serverScript()
this.Label = __EX_VARIABLE__.component.text()
this.InteractButton = __EX_VARIABLE__.component.button()
this.ReadyButton = __EX_VARIABLE__.component.button()
this.CancelButton = __EX_VARIABLE__.component.button()
this.StatusSupplyA = __EX_VARIABLE__.worldEntity()
this.StatusSupplyB = __EX_VARIABLE__.worldEntity()
this.StatusPrep = __EX_VARIABLE__.worldEntity()
this.StatusStove = __EX_VARIABLE__.worldEntity()
this.StatusPlate = __EX_VARIABLE__.worldEntity()
this.StatusPassNorth = __EX_VARIABLE__.worldEntity()
this.StatusPassSouth = __EX_VARIABLE__.worldEntity()
this.StatusTable1 = __EX_VARIABLE__.worldEntity()
this.StatusTable2 = __EX_VARIABLE__.worldEntity()
this.StatusTable3 = __EX_VARIABLE__.worldEntity()
this.StatusTable4 = __EX_VARIABLE__.worldEntity()
this.StatusWash = __EX_VARIABLE__.worldEntity()
this.StatusTrash = __EX_VARIABLE__.worldEntity()
this.StatusChair1 = __EX_VARIABLE__.worldEntity()
this.StatusChair2 = __EX_VARIABLE__.worldEntity()
this.StatusChair3 = __EX_VARIABLE__.worldEntity()
this.StatusChair4 = __EX_VARIABLE__.worldEntity()
this.TimerLabel = __EX_VARIABLE__.component.text()
this.PromptLabel = __EX_VARIABLE__.component.text()
this.PromptRoot = __EX_VARIABLE__.uiEntity()
this.ReadyRoot = __EX_VARIABLE__.uiEntity()
this.CancelRoot = __EX_VARIABLE__.uiEntity()
this.GoldLabel = __EX_VARIABLE__.component.text()
this.FoodRaw = __EX_VARIABLE__.worldEntity()
this.FoodChopped = __EX_VARIABLE__.worldEntity()
this.FoodCooked = __EX_VARIABLE__.worldEntity()
this.FoodReady = __EX_VARIABLE__.worldEntity()
this.FoodDirty = __EX_VARIABLE__.worldEntity()
this.ActionGauge = __EX_VARIABLE__.component.slider()
this.ActionGaugeRoot = __EX_VARIABLE__.uiEntity()
this.Presentation = __EX_VARIABLE__.clientScript()
this.RecipeSelect = __EX_VARIABLE__.component.button()
this.RecipeSelectLabel = __EX_VARIABLE__.component.text()
this.IngredientSelect = __EX_VARIABLE__.component.button()
this.IngredientSelectLabel = __EX_VARIABLE__.component.text()
this.KitchenUse = __EX_VARIABLE__.component.button()
this.KitchenUseLabel = __EX_VARIABLE__.component.text()
this.KitchenTake = __EX_VARIABLE__.component.button()
this.KitchenTakeLabel = __EX_VARIABLE__.component.text()
this.KitchenCancel = __EX_VARIABLE__.component.button()
this.KitchenCancelLabel = __EX_VARIABLE__.component.text()
this.RecipeDetails = __EX_VARIABLE__.component.text()
-- Append UI references; preserve all existing serialized expose positions.
this.Order2 = __EX_VARIABLE__.component.text()
this.Order3 = __EX_VARIABLE__.component.text()
this.Order4 = __EX_VARIABLE__.component.text()
this.MenuRoot = __EX_VARIABLE__.uiEntity()
this.IngredientRoot = __EX_VARIABLE__.uiEntity()
this.CancelActionRoot = __EX_VARIABLE__.uiEntity()
this.PreviewRoot = __EX_VARIABLE__.worldEntity()
this.SuppliesRoot = __EX_VARIABLE__.worldEntity()
this.CrateLibrary = __EX_VARIABLE__.worldEntity()
this.OrderIcon1 = __EX_VARIABLE__.uiGameObject()
this.OrderIcon2 = __EX_VARIABLE__.uiGameObject()
this.OrderIcon3 = __EX_VARIABLE__.uiGameObject()
this.OrderIcon4 = __EX_VARIABLE__.uiGameObject()
this.IconStew = __EX_VARIABLE__.asset.texture2D()
this.IconSteak = __EX_VARIABLE__.asset.texture2D()
this.IconDessert = __EX_VARIABLE__.asset.texture2D()
this.IconBurger = __EX_VARIABLE__.asset.texture2D()
this.IconPizza = __EX_VARIABLE__.asset.texture2D()
-- Append only: existing Inspector reference positions stay unchanged.
this.ActionIcon = __EX_VARIABLE__.uiGameObject()
this.ActionPickup = __EX_VARIABLE__.asset.texture2D()
this.ActionPlace = __EX_VARIABLE__.asset.texture2D()
this.ActionPrep = __EX_VARIABLE__.asset.texture2D()
this.ActionCook = __EX_VARIABLE__.asset.texture2D()
this.ActionFry = __EX_VARIABLE__.asset.texture2D()
this.ActionPlate = __EX_VARIABLE__.asset.texture2D()
this.ActionServe = __EX_VARIABLE__.asset.texture2D()
this.ActionWash = __EX_VARIABLE__.asset.texture2D()
this.ActionDiscard = __EX_VARIABLE__.asset.texture2D()
this.ActionWait = __EX_VARIABLE__.asset.texture2D()
this.OrderRoot1 = __EX_VARIABLE__.uiEntity()
this.OrderRoot2 = __EX_VARIABLE__.uiEntity()
this.OrderRoot3 = __EX_VARIABLE__.uiEntity()
this.OrderRoot4 = __EX_VARIABLE__.uiEntity()
-- Progress UI references are appended to preserve serialized bindings.
this.WorkProgressRoot = __EX_VARIABLE__.uiEntity()
this.WorkProgress = __EX_VARIABLE__.component.slider()
this.WorkProgressLabel = __EX_VARIABLE__.component.text()
this.WorkProgressFill = __EX_VARIABLE__.uiGameObject()
this.HeatProgressRoot = __EX_VARIABLE__.uiEntity()
this.HeatProgress = __EX_VARIABLE__.component.slider()
this.HeatProgressLabel = __EX_VARIABLE__.component.text()
this.HeatProgressFill = __EX_VARIABLE__.uiGameObject()
-- Unused gauge slots retain the existing serialized binding order.
this.WaitProgress1 = __EX_VARIABLE__.component.slider()
this.WaitProgress1Fill = __EX_VARIABLE__.uiGameObject()
this.WaitProgressRoot1 = __EX_VARIABLE__.uiEntity()
this.WaitProgress2 = __EX_VARIABLE__.component.slider()
this.WaitProgress2Fill = __EX_VARIABLE__.uiGameObject()
this.WaitProgressRoot2 = __EX_VARIABLE__.uiEntity()
this.WaitProgress3 = __EX_VARIABLE__.component.slider()
this.WaitProgress3Fill = __EX_VARIABLE__.uiGameObject()
this.WaitProgressRoot3 = __EX_VARIABLE__.uiEntity()
this.WaitProgress4 = __EX_VARIABLE__.component.slider()
this.WaitProgress4Fill = __EX_VARIABLE__.uiGameObject()
this.WaitProgressRoot4 = __EX_VARIABLE__.uiEntity()
this.ShiftProgress = __EX_VARIABLE__.component.slider()
this.ShiftProgressFill = __EX_VARIABLE__.uiGameObject()
-- Append only: compact table visuals preserve all existing Inspector bindings.
this.OrderAtlas = __EX_VARIABLE__.asset.texture2D()
-- Circular customer countdown references preserve serialized binding order.
this.OrderRing1 = __EX_VARIABLE__.uiGameObject()
this.OrderRing2 = __EX_VARIABLE__.uiGameObject()
this.OrderRing3 = __EX_VARIABLE__.uiGameObject()
this.OrderRing4 = __EX_VARIABLE__.uiGameObject()
this.OrderRingAtlas = __EX_VARIABLE__.asset.texture2D()
---@type table|nil
local state = nil
---@type table|nil
local pending = nil
---@type table|nil
local lastCommand = nil
---@type string|nil
local lastObservedTaskId = nil
---@type number
local noticeUntil = 0
---@type sg.InputService|nil
local input = nil
local sequence, elapsed, poll, lastSnapshot = 0, 0, 0, 0
local rewardToastUntil, rewardToastGold = 0, 0
local notice = "서버 연결 중 · 서로 다른 사용자 2명이 필요합니다"
local reasons={OUT_OF_RANGE="작업대에 더 가까이 이동하세요",WORLD_NOT_READY="캐릭터 준비 대기",
OUTSIDE_COOKING_FLOOR="바닥에서 내려놓아 주세요",GROUND_ITEM_MISSING="동료가 먼저 집었어요",HANDS_FULL="소지품을 먼저 내려놓으세요",HANDS_EMPTY="소지품이 없습니다",HANDS_NOT_EMPTY="손을 비워 주세요",
COUNTER_FULL="작업대가 가득 찼습니다",COUNTER_EMPTY="작업대가 비었습니다",STATION_FULL="작업대가 가득 찼습니다",STATION_EMPTY="작업대가 비었습니다",
WRONG_INGREDIENT="재료와 작업대를 확인하세요",WRONG_INGREDIENTS="메뉴·재료·조리 단계를 확인하세요",
WRONG_OR_UNREADY_FOOD="주문과 다른 음식이거나 미완성입니다",MENU_NOT_AVAILABLE="현재 스테이지의 메뉴가 아닙니다",
INGREDIENT_NOT_SUPPLIED="선택한 메뉴의 재료 공급대를 확인하세요",COOK_CONTEXT_LOST="재료 또는 작업대 상태가 바뀌었습니다",
PREPARED_ITEM_PRESERVED="손질한 재료와 음식은 교체되지 않습니다",ALREADY_HOLDING_INGREDIENT="이미 같은 재료를 들고 있어요",
USER_CANCELLED="재료와 진행률을 보존했습니다",CANCELLED_BEFORE_START="작업 시작 전 취소했습니다",
RESOURCE_BUSY="작업 중인 기구입니다",PLAYER_BUSY="진행 중인 작업이 있습니다",
NEED_READY_FOOD="주문에 맞는 완성 음식이 필요합니다",WASH_DIRTY_PLATE="접시는 설거지대로 가져가세요",
SESSION_NOT_ACTIVE="영업 시작을 기다려 주세요",RESOURCE_VERSION_CONFLICT="상태가 바뀌었습니다. 다시 눌러주세요"}
local function nearest()
    local player=this.serviceApi.playerService.localPlayer
    if not state or not player or not player.character then return nil,math.huge end
    local p=player.character.position
    local best,distance=nil,math.huge
    local usable,usableDistance=nil,math.huge
    for _, station in pairs(state.stations) do
        local value=math.sqrt((p.x-station.x)^2+(p.z-station.z)^2)
        if value<distance or (value==distance and best and station.id<best.id) then best,distance=station,value end
        if station.kind~="Observe" and value<=station.range and
            (value<usableDistance or (value==usableDistance and usable and station.id<usable.id)) then
            usable,usableDistance=station,value
        end
    end
    local participant=state.participants[state.participantId]
    if participant and not (participant.slots[1] or participant.slots["1"]) then
        for id,food in pairs(state.items) do
            local point=food.groundPosition
            if food.location=="Ground" and not food.ownerId and point then
                local value=math.sqrt((p.x-point.x)^2+(p.z-point.z)^2)
                if value<=1.6 and (value<usableDistance or (value==usableDistance and usable and id<(usable.itemId or usable.id))) then
                    usable={id="Ground",kind="Ground",label=food.label or "음식",x=point.x,y=point.y,z=point.z,
                        range=1.6,itemId=id,itemIds={id}}
                    usableDistance=value
                end
            end
        end
    end
    if usable then return usable,usableDistance end
    return best,distance
end
local function apply(payload,resultPayload,hello)
    local ok,value=pcall(json.decode,payload)
    if not ok or type(value)~="table" or type(value.sessionId)~="string" or type(value.revision)~="number"
        or type(value.participants)~="table" or type(value.items)~="table" or type(value.stations)~="table"
        or type(value.orders)~="table" or type(value.tasks)~="table"
        or type(value.metadata)~="table" or type(value.metadata.recipeGold)~="table"
        or type(value.metadata.stage)~="table" or type(value.metadata.recipes)~="table" or type(value.metadata.ingredients)~="table"
        or type(value.metadata.gold)~="number" or type(value.metadata.completedServiceMissions)~="number"
        or not value.participants[value.participantId] then return end
    if state and state.sessionId~=value.sessionId then return end
    if not state and not hello then return end
    lastSnapshot=elapsed
    if not state then notice="연결 완료 · 동료의 스폰을 기다립니다" end
    if not state or value.revision>state.revision then
        if state and state.epoch~=value.epoch then pending=nil; lastCommand=nil; lastObservedTaskId=nil end
        local reward=value.metadata.lastMissionReward
        local previous=state and state.metadata.lastMissionReward
        if state and reward and (not previous or previous.id~=reward.id) then
            rewardToastGold=reward.gold; rewardToastUntil=elapsed+2.5
        end
        state=value
    end
    if state and value.revision==state.revision and value.metadata.actorViews then
        state.metadata.actorViews=value.metadata.actorViews
    end
    local valid,result=pcall(json.decode,resultPayload)
    if valid and type(result)=="table" and pending and result.sessionId==state.sessionId
        and result.epoch==pending.epoch and result.commandId==pending.commandId then
        pending=nil
        notice=result.status.." · "..(reasons[result.reason] or tostring(result.reason or ""))
        noticeUntil=elapsed+4
        this.scriptObject:Log("[HF EXCEPTION CLIENT] "..state.participants[state.participantId].role.." #"..tostring(result.commandId).." "..notice.." revision="..tostring(state.revision))
    end
end
__CLIENT_CALL__(this,sg.Type.string,sg.Type.string)
function this.Welcome(payload,result) apply(payload,result,true) end
__CLIENT_CALL__(this,sg.Type.string,sg.Type.string)
function this.Snapshot(payload,result) apply(payload,result,false) end
local function send(c)
    if not state or elapsed-lastSnapshot>3 then notice="서버 상태 재확인 중"; return end
    if pending then notice="이전 요청 결과 확인 중"; return end
    sequence=sequence+1
    c.sessionId=state.sessionId; c.epoch=state.epoch; c.commandId=sequence
    pending=c; lastCommand=c
    this.scriptObject:CallServer(this.Server,"Command",json.encode(c))
end
function this.Cancel()
    if not state or elapsed-lastSnapshot>3 then return end
    if pending and pending.action=="CancelTask" then this.Retry(); return end
    local p=state.participants[state.participantId]
    local taskId=p.taskId
    if not taskId then
        local station,distance=nearest()
        local id=station and distance<=station.range and state.locks["station:"..station.id]
        local task=id and state.tasks[id]
        if task and task.participantId==p.id then taskId=id end
    end
    if not taskId and pending and (pending.action=="Cook" or pending.autoProcess==true) then
        -- Match ActionTaskService.MakeId even when JSON decodes integer fields as floats.
        taskId=string.format("%d:%s:%.0f:%.0f",#state.participantId,state.participantId,pending.epoch,pending.commandId)
    end
    if taskId then
        -- Snapshot can reveal the running task before its command reply arrives.
        -- Cancellation must supersede that pending request; authority remains on the server.
        pending=nil
        send({action="CancelTask",taskId=taskId,expectedVersions={}})
    end
end
local function contains(list,value)
    for _,v in ipairs(list or {}) do if v==value then return true end end
    return false
end
local function stationItems(station)
    return station.itemIds or (station.itemId and {station.itemId} or {})
end
local function matchingStep(station,extra,partial)
    local counts,recipeId={},nil
    local function add(item)
        if not item or item.missionId or not item.token or item.quality=="Ready" or (recipeId and item.recipeId~=recipeId) then return false end
        recipeId=item.recipeId;counts[item.token]=(counts[item.token] or 0)+1;return true
    end
    for _,id in ipairs(stationItems(station)) do if not add(state.items[id]) then return nil end end
    if extra and not add(extra) then return nil end
    local recipe=recipeId and state.metadata.recipes[recipeId]
    if not recipe then return nil end
    for _,step in ipairs(recipe.steps) do
        if contains(station.operations,step.operation) then
            local valid=true
            for token,n in pairs(counts) do if not step.inputs[token] or n>step.inputs[token] then valid=false end end
            if not partial then for token,n in pairs(step.inputs) do if counts[token]~=n then valid=false end end end
            if valid then return step,recipe end
        end
    end
end
local function tableOrder(station)
    return station and station.orderId and state.orders[station.orderId]
end
local function canReturnRaw(item)
    return item~=nil and item.quality=="Raw" and not item.missionId and not item.stepId
        and state.metadata.ingredients[item.token]~=nil and (not item.actionProgress or next(item.actionProgress)==nil)
end
local function canSwap(station,item)
    return station and station.kind=="Supply" and canReturnRaw(item)
        and station.ingredients and station.ingredients[1]~=item.token
end
local function isInVillage()
    local views = state and state.metadata.actorViews
    local view = views and views[state.participantId]
    return view ~= nil and view.level == "Village"
end
local function floorCommand(action,item)
    if not state or not item then return end
    if isInVillage() then notice="소지품은 가게 안에서 사용할 수 있어요";return end
    local p=state.participants[state.participantId]
    send({action=action,targetId="Ground",itemId=item.id,itemVersion=item.version,expectedVersions={
        {collection="participants",id=p.id,version=p.version},
        {collection="items",id=item.id,version=item.version}}})
end
local function interaction(forcePickup)
    if not state then notice="서버 연결 대기";return end
    local station,distance=nearest()
    if not station or distance>station.range then
        local p=state.participants[state.participantId];local held=p.slots[1] or p.slots["1"]
        if held and not forcePickup then floorCommand("Drop",state.items[held])
        else notice="음식이나 작업대로 이동하세요" end
        return
    end
    if station.kind=="Ground" then floorCommand("Pickup",state.items[station.itemId]);return end
    local p=state.participants[state.participantId];local held=p.slots[1] or p.slots["1"]
    local item=held and state.items[held];local ids=stationItems(station)
    local versions={{collection="participants",id=p.id,version=p.version},{collection="stations",id=station.id,version=station.version}}
    if item then versions[#versions+1]={collection="items",id=held,version=item.version} end
    for _,id in ipairs(ids) do versions[#versions+1]={collection="items",id=id,version=state.items[id].version} end
    local order=tableOrder(station)
    if order then versions[#versions+1]={collection="orders",id=order.id,version=order.version} end
    local action="Observe"
    if forcePickup then action="Pickup"
    elseif station.kind=="Supply" then action="Pickup"
    elseif station.kind=="Table" then action=item and "Serve" or "Pickup"
    elseif station.kind=="Trash" then action="Drop"
    elseif station.operations or station.kind=="Wash" then
        if item then action="Drop"
        elseif matchingStep(station,nil,false) or (station.kind=="Wash" and station.itemId) then action="Cook"
        else action="Pickup" end
    end
    local itemId=held
    if action=="Cook" then itemId=ids[1]
    elseif action=="Pickup" and station.kind~="Supply" then itemId=ids[#ids] end
    local commandItem=itemId and state.items[itemId]
    send({action=action,autoProcess=action=="Drop",targetId=station.id,itemId=itemId,
        itemVersion=commandItem and commandItem.version,
        orderId=order and order.id,orderVersion=order and order.version,expectedVersions=versions})
end
function this.Interact() interaction(false) end
function this.Take()
    if not state then return end
    local p=state.participants[state.participantId]
    local held=p.slots[1] or p.slots["1"]
    local station,distance=nearest()
    if held and station and distance<=station.range and canSwap(station,state.items[held]) then interaction(true);return end
    if held then floorCommand("Drop",state.items[held]);return end
    interaction(true)
end
function this.Retry()
    local command=pending or lastCommand
    if not state or not command or not this.Server then return end
    if command.sessionId~=state.sessionId or command.epoch~=state.epoch then return end
    -- Re-query exactly the same command, including after its first acknowledgement.
    pending=command
    this.scriptObject:CallServer(this.Server,"Command",json.encode(command))
end
---@param action string
---@param buttonState sg.ButtonState
function this.OnInput(action,buttonState)
    if buttonState~=sg.ButtonState.Press then return end
    if action=="Custom Interaction" then this.Interact()
    elseif action=="AdditionalAction1" then this.Cancel()
    elseif action=="AdditionalAction4" then this.Retry() end
end
---@type sg.Character|nil
local jumpDisabledCharacter = nil
local function disableLocalJump()
    local player=this.serviceApi.playerService.localPlayer
    local character=player and player.character
    if not character then jumpDisabledCharacter=nil; return end
    if character==jumpDisabledCharacter then return end
    -- Retry until the input controller exists, including after a respawn.
    for _,child in ipairs(character:GetChildren()) do
        local matches,controller=child:CastByType(typeof(sg.CharacterInputController))
        if matches and controller then
            controller:SetJumpActionEnabled(false)
            jumpDisabledCharacter=character
            return
        end
    end
end
function this.OnStart()
    disableLocalJump()
    json = require("cjson")
    for _,key in ipairs({"WorkProgressRoot","HeatProgressRoot"}) do
        if this[key] then this[key]:SetActive(false) end
    end
    if this.ActionGaugeRoot then this.ActionGaugeRoot:SetActive(false) end
    if this.ActionGauge then this.ActionGauge.value=0 end
    if this.PromptRoot then this.PromptRoot:SetActive(false) end
    if this.CancelRoot then this.CancelRoot:SetActive(false) end
    if this.ReadyRoot then this.ReadyRoot:SetActive(false) end
    if this.MenuRoot then this.MenuRoot:SetActive(false) end
    if this.IngredientRoot then this.IngredientRoot:SetActive(false) end
    if this.PreviewRoot then this.PreviewRoot:SetActive(false) end
    for i=1,4 do local root=this["OrderRoot"..i];if root then root:SetActive(false) end end
    input=this.serviceApi.inputService
    input.OnButtonAction:AddListener(this.OnInput)
    if this.InteractButton then this.InteractButton.onClick:AddListener(this.Interact) end
    if this.CancelButton then this.CancelButton.onClick:AddListener(this.Cancel) end
    if this.KitchenUse then this.KitchenUse.onClick:AddListener(this.Interact) end
    if this.KitchenTake then this.KitchenTake.onClick:AddListener(this.Take) end
    if this.KitchenCancel then this.KitchenCancel.onClick:AddListener(this.Cancel) end
end
local worldLabels = {}
local stationKeys = {"SupplyA","SupplyB","Prep","Stove","Plate","PassNorth","PassSouth","Table1","Table2","Table3","Table4","Wash","Trash","Chair1","Chair2","Chair3","Chair4"}
local function heldItem(p)
    local id=p.slots[1] or p.slots["1"]
    return id and state.items[id]
end
local function worldLabel(key)
    if worldLabels[key] then return worldLabels[key] end
    local ref=this["Status"..key]
    if not ref then return nil end
    local objectFound,object=ref:CastByType(typeof(sg.WorldObject))
    if not objectFound or not object then return nil end
    local found,label=object:GetComponentByType(typeof(sg.TextMeshPro))
    if found and label then worldLabels[key]=label; return label end
    return nil
end
-- Presentation only: progress never completes a server task.
---@param task table
---@return number, number
local function taskProgress(task)
    local displayTime=state.stageTime
    if state.phase=="Running" and elapsed-lastSnapshot<=3 then displayTime=displayTime+math.min(.2,elapsed-lastSnapshot) end
    local remaining=math.max(0,task.finishAt-displayTime)
    local ratio=math.max(0,math.min(1,1-remaining/math.max(task.duration,0.01)))
    return ratio,remaining
end
---@param ratio number
---@return string
local function renderWorld()
    -- Graphical station meters replace the old text-based world gauges.
    for _,key in ipairs(stationKeys) do
        local label=worldLabel(key)
        if label then label.text="" end
        local ref=this["Status"..key]
        if ref then ref:SetActive(false) end
    end
end
---@param label sg.TextMeshProUGUI|nil
---@param value string
local function setText(label,value)
    if label and label.text~=value then label.text=value end
end
local visible={}
---@param key string
---@param show boolean
local function showUI(key,show)
    if this[key] and visible[key]~=show then this[key]:SetActive(show); visible[key]=show end
end
-- These are presentation keys, not framework APIs or server permissions.
local operationVisuals={
    Chop={"손질","ActionPrep"},Mix={"혼합","ActionPrep"},Roll={"반죽","ActionPrep"},
    PrepareCup={"컵 준비","ActionPlate"},Pot={"끓이기","ActionCook"},Pan={"굽기","ActionFry"},
    Oven={"오븐","ActionCook"},Assemble={"조합","ActionPlate"},Top={"토핑","ActionPlate"},
    Plate={"담기","ActionPlate"},FillCup={"채우기","ActionPlate"},Finish={"마무리","ActionServe"}
}
---@param operation string|nil
---@return string, string
local function operationVisual(operation)
    local visual=operationVisuals[operation]
    if visual then return visual[1],visual[2] end
    return "조리","ActionCook"
end
---@param station table|nil
---@param item table|nil
---@return string, boolean, string
local function actionHint(station,item)
    if not station then return item and "놓기" or "이동",item~=nil,item and "ActionPlace" or "ActionPickup" end
    if station.kind=="Ground" then return "집기",true,"ActionPickup" end
    if station.kind=="Supply" then
        if not item then return "집기",true,"ActionPickup" end
        if canSwap(station,item) then return "교체",true,"ActionPickup" end
        return canReturnRaw(item) and "소지 중" or "먼저 놓기",false,"ActionPickup"
    end
    if station.kind=="Trash" then return "버리기",item~=nil,"ActionDiscard" end
    if station.kind=="Table" then
        local order=tableOrder(station)
        if item then
            local usable=order and order.state=="Active" and item.quality=="Ready" and item.recipeId==order.recipeId
            return "서빙",usable==true,"ActionServe"
        end
        return "접시 회수",order~=nil and order.state=="Served","ActionPlate"
    end
    if station.kind=="Wash" then
        return "설거지",(item and item.quality=="Dirty" and not station.itemId) or (not item and station.itemId~=nil),"ActionWash"
    end
    if station.operations then
        local ids=stationItems(station);local step=matchingStep(station,item,false)
        if item and #ids>=(station.capacity or 1) then return "가득 참",false,"ActionPlace" end
        if step then
            local label,icon=operationVisual(step.operation)
            return label,true,icon
        end
        if item then return "놓기",matchingStep(station,item,true)~=nil or (station.kind=="Pass" and #ids==0),"ActionPlace" end
        if #ids>0 then return "집기",true,"ActionPickup" end
        return "재료 필요",false,"ActionPickup"
    end
    return "이동",false,"ActionPickup"
end
---@type string|nil
local lastActionVisual=nil
---@param label string
---@param iconKey string
---@param enabled boolean
local function renderActionVisual(label,iconKey,enabled)
    setText(this.KitchenUseLabel,label)
    local key=iconKey..(enabled and ":ready" or ":disabled")
    if this.ActionIcon and key~=lastActionVisual then
        local found,raw=this.ActionIcon:GetComponentByType(typeof(sg.UI.RawImage))
        local texture=this[iconKey] or this.ActionPickup
        if found and raw and texture then
            raw.texture=texture
            raw.color=sg.Color.New(1,1,1,enabled and 1 or 0.45)
            lastActionVisual=key
        end
    end
end
local hiddenSystemUI={}
local function hideUnusedControls()
    -- These exact Scene controls are separate from the movement joystick.
    for _,name in ipairs({"Btn_Action_Jump","Btn_Action_Dash","QuickSlotBarUI","HF_MissionPicture","HF_ServiceHUD"}) do
        local refs=hiddenSystemUI[name]
        if not refs or #refs==0 then
            refs=this.serviceApi.uiService:FindAll(name);hiddenSystemUI[name]=refs
        end
        for _,ref in ipairs(refs or {}) do ref:SetActive(false) end
    end
end
local function clockText(seconds)
    seconds=math.max(0,math.ceil(seconds))
    return string.format("%02d:%02d",math.floor(seconds/60),seconds%60)
end
-- HUD meters project authoritative state; they never complete gameplay actions.
local meterColors={moss={.69,.84,.48},honey={1,.79,.38},coral={1,.46,.35},sky={.57,.82,.84},paused={.70,.68,.62}}
local meterImages={}
---@param key string
---@param ratio number
---@param tone string
local function setMeter(key,ratio,tone)
    ratio=math.max(0,math.min(1,ratio or 0))
    if this[key] then this[key].value=ratio end
    local ref=this[key.."Fill"]
    if ref then
        local raw=meterImages[key]
        if not raw then
            local found,component=ref:GetComponentByType(typeof(sg.UI.RawImage))
            if found then raw=component;meterImages[key]=raw end
        end
        if raw then
            local color=meterColors[tone] or meterColors.moss
            raw.color=sg.Color.New(color[1],color[2],color[3],1)
        end
    end
end
---@return number
local function displayClock()
    local now=state and state.stageTime or 0
    if state and state.phase=="Running" and elapsed-lastSnapshot<=3 then now=now+math.min(.2,elapsed-lastSnapshot) end
    return now
end
---@param order table|nil
---@return number, number
local function waitProgress(order)
    if not order or order.state~="Active" then return 0,0 end
    local deadline=order.deadline or state.metadata.stage.duration
    local remaining=math.max(0,deadline-displayClock())
    local duration=math.max(.01,deadline-(order.createdAt or 0))
    return math.max(0,math.min(1,remaining/duration)),remaining
end
---@param station table|nil
---@return number|nil, string|nil
local function savedProgress(station)
    if not station then return nil end
    for _,id in ipairs(stationItems(station)) do
        local food=state.items[id]
        for _,saved in pairs(food and food.actionProgress or {}) do
            local valid=saved.quality==food.quality and saved.attemptId==food.attemptId and saved.duration>0 and saved.elapsed>0
            local count=0
            for memberId,token in pairs(saved.fingerprint or {}) do
                count=count+1
                local member=state.items[memberId]
                if not member or member.token~=token or member.location~=station.id or member.ownerId then valid=false end
            end
            if saved.fingerprint and count~=#stationItems(station) then valid=false end
            if valid then return math.max(0,math.min(1,saved.elapsed/saved.duration)),"진행 저장 · 이어 하기" end
        end
    end
    return nil
end
local previousWorkId=nil
local previousWorkStation=nil
local completedWorkUntil=0
local progressTargets={}
---@type sg.GameCamera|nil
local progressCamera=nil
local function updateProgressPositions()
    if not progressCamera then progressCamera=this.serviceApi.world:Find("GameCamera",typeof(sg.GameCamera)) end
    for _,key in ipairs({"WorkProgressRoot","HeatProgressRoot"}) do
        local root=this[key]
        local station=state and state.stations[progressTargets[key]]
        local show=root~=nil and station~=nil and progressCamera~=nil
        if show then
            local point=progressCamera:WorldToScreenPoint(sg.Vector3.New(station.x,station.y+2.5,station.z))
            show=point.z>0 and point.x>=0 and point.x<=progressCamera.pixelWidth
                and point.y>=0 and point.y<=progressCamera.pixelHeight
            if show then
                local ui=this.serviceApi.uiService
                local depth=ui:WorldToScreenPoint(root.position).z
                root.position=ui:ScreenToWorldPoint(sg.Vector3.New(point.x,point.y,depth))
            end
        end
        showUI(key,show==true)
    end
end
---@param station table|nil
---@param activeTask table|nil
---@param fresh boolean
local function renderProgress(station,activeTask,fresh)
    local playing=state and (state.phase=="Running" or state.phase=="Suspended")
    local stopped=not fresh or (state and state.phase=="Suspended")
    local ratio,label,tone=nil,nil,"moss"
    local workStation=station and station.id
    if playing and activeTask and activeTask.state=="Running" then
        local seconds
        ratio,seconds=taskProgress(activeTask)
        local operation=activeTask.label or operationVisual(activeTask.operation)
        if activeTask.stationId=="Wash" then operation="설거지" end
        label=operation.." · "..math.floor(math.min(ratio,.99)*100).."%  "..string.format("%.1f초",seconds)
        if ratio>=1 then label=operation.." · 완료 확인 중" end
        previousWorkId=activeTask.id
        workStation=activeTask.stationId
        previousWorkStation=workStation
        completedWorkUntil=0
    elseif playing then
        if previousWorkId then
            local finished=state.tasks[previousWorkId]
            if finished and finished.state=="Completed" then completedWorkUntil=elapsed+.9 end
            previousWorkId=nil
        end
        ratio,label=savedProgress(station)
        if ratio then tone="paused";label=label.." · "..math.floor(ratio*100).."%"
        elseif elapsed<completedWorkUntil then ratio=1;label="작업 완료";tone="sky";workStation=previousWorkStation end
    end
    progressTargets.WorkProgressRoot=ratio~=nil and workStation or nil
    if ratio then
        setMeter("WorkProgress",ratio,stopped and "paused" or tone)
        setText(this.WorkProgressLabel,"")
    end
    -- Heat continues when either player leaves the station.
    local stove=playing and state.stations.Stove
    local heatId=stove and state.locks and state.locks["station:Stove"]
    local heat=heatId and state.tasks[heatId]
    local heatRatio,heatLabel,heatTone=nil,nil,"honey"
    if heat and heat.state=="Running" then
        local seconds
        heatRatio,seconds=taskProgress(heat)
        local operation=operationVisual(heat.operation)
        heatLabel=operation.." · "..math.floor(math.min(heatRatio,.99)*100).."%  "..string.format("%.1f초",seconds)
        if heatRatio>=1 then heatLabel="화구 · 완료 확인 중" end
    elseif stove then
        heatRatio,heatLabel=savedProgress(stove);heatTone="paused"
        if not heatRatio then
            for _,id in ipairs(stationItems(stove)) do
                local food=state.items[id]
                if food and (food.quality=="Cooked" or food.quality=="Ready") then heatRatio=1;heatLabel="화구 완료 · 꺼내기";heatTone="sky";break end
            end
        end
    end
    progressTargets.HeatProgressRoot=heatRatio~=nil and progressTargets.WorkProgressRoot~="Stove" and "Stove" or nil
    updateProgressPositions()
    if heatRatio then
        setMeter("HeatProgress",heatRatio,stopped and "paused" or heatTone)
        setText(this.HeatProgressLabel,"")
    end
    for i=1,4 do
        local id=state and state.metadata.stage.orderTables[i]
        local order=id and tableOrder(state.stations[id])
        local wait=waitProgress(order)
        local waitTone=wait<=.25 and "coral" or (wait<=.5 and "honey" or "moss")
        if not order or order.state~="Active" then
            wait=(order and (order.state=="Eating" or order.state=="Served" or order.state=="Washing")) and 1 or 0
            waitTone="sky"
        end
        -- 101 transparent radial frames avoid unsupported Sprite sub-asset assignment.
        -- Index 0 is empty; 100 is full. Client display never completes an order.
        local key="OrderRing"..i
        local ref=this[key]
        if ref and this.OrderRingAtlas then
            local raw=meterImages[key]
            if not raw then
                local found,component=ref:GetComponentByType(typeof(sg.UI.RawImage))
                if found and component then raw=component;meterImages[key]=raw end
            end
            if raw then
                local ratio=order and order.state=="Active" and wait or 0
                local frame=math.max(0,math.min(100,math.floor(ratio*100+.5)))
                raw.texture=this.OrderRingAtlas
                raw.uvRect=sg.Rect.New((frame%11)/11,(9-math.floor(frame/11))/10,1/11,1/10)
                local color=meterColors[stopped and "paused" or waitTone] or meterColors.moss
                raw.color=sg.Color.New(color[1],color[2],color[3],1)
            end
        end
    end
end

-- Atlas cells are generated from the checked RecipeData ingredient / operation lists.
-- Keep the 4-column, 5-row cell mapping in output/ui/compact-orders-v3/manifest.json.
local orderRecipeCells={ForestStew=0,Steak=1,Dessert=2,Burger=3,Cheeseburger=4,Salad=5,
    CheesePizza=6,MushroomPizza=7,PepperoniPizza=8,SteakSet=9,BistroBurger=10,
    GardenSalad=11,CupDessert=12,ColdDessert=13}
local orderStateCells={Arriving=18,Eating=14,Served=15,Washing=16,Expired=17,Closed=17}
local orderImages={}
---@param index number
---@param order table|nil
local function renderOrderVisual(index,order)
    local icon=this["OrderIcon"..index]
    if not icon or not this.OrderAtlas then return end
    local raw=orderImages[index]
    if not raw then
        local found,component=icon:GetComponentByType(typeof(sg.UI.RawImage))
        if not found or not component then return end
        raw=component;orderImages[index]=raw
    end
    local cell=order and (orderStateCells[order.state] or orderRecipeCells[order.recipeId]) or 18
    cell=cell or 18
    raw.texture=this.OrderAtlas
    raw.uvRect=sg.Rect.New((cell%4)/4,(4-math.floor(cell/4))/5,1/4,1/5)
end
local function renderHUD(station,distance)
    hideUnusedControls()
    local fresh=state~=nil and elapsed-lastSnapshot<=3
    local village=isInVillage()
    local running=fresh and state.phase=="Running"
    local p=state and state.participants[state.participantId];local item=p and heldItem(p)
    local task=p and p.taskId and state.tasks[p.taskId]
    local working=task and task.state=="Running"
    local near=running and not village and station and distance<=station.range
    local hint,usable,iconKey=actionHint(near and station or nil,item)
    local equipmentId=near and state.locks["station:"..station.id]
    local equipment=equipmentId and state.tasks[equipmentId]
    local cancelTask=working and task or nil
    if equipment and equipment.participantId==p.id then cancelTask=equipment end
    local activeTask=working and task or equipment
    if activeTask then
        local activeStation=state.stations[activeTask.stationId]
        if activeStation and activeStation.kind=="Wash" then hint,iconKey="설거지","ActionWash"
        else hint,iconKey=operationVisual(activeTask.operation) end
        hint=hint.." 중";usable=false
    end
    if not running then hint,iconKey="대기","ActionWait";usable=false end
    if pending then hint,iconKey="확인 중","ActionWait";usable=false end
    if village then hint,iconKey="가게로 이동","ActionWait";usable=false end
    renderProgress(station and distance<=station.range and station or nil,activeTask,fresh)
    showUI("ActionGaugeRoot",false);showUI("PromptRoot",false);showUI("CancelRoot",false)
    showUI("MenuRoot",false);showUI("IngredientRoot",false)
    showUI("CancelActionRoot",running and cancelTask~=nil)
    if this.KitchenUse then this.KitchenUse.interactable=running and usable and not pending and not working or false end
    local swap=near and not working and not pending and not equipment and canSwap(station,item)
    local canTake=near and not item and not working and not pending and not equipment and
        (station.kind=="Supply" or #stationItems(station)>0 or (station.kind=="Table" and tableOrder(station) and tableOrder(station).state=="Served"))
    if this.KitchenTake then this.KitchenTake.interactable=running and not village and not working and not pending and (item~=nil or canTake) or false end
    if this.KitchenCancel then this.KitchenCancel.interactable=running and cancelTask~=nil or false end
    renderActionVisual(hint,iconKey,running and usable and not pending and not working or false)
    setText(this.KitchenCancelLabel,"취소")
    local heldText="<size=14>소지품 · 빈손</size>\n<b>재료 진열대로 이동</b>"
    if item then
        local quality=({Raw="준비 전",Chopped="손질·준비 완료",Cooked="조리 완료",Ready="서빙 가능",Dirty="세척 필요"})[item.quality] or item.quality
        local recipe=state.metadata.recipes[item.recipeId]
        heldText="<size=14>"..(item.missionId and "임무 음식" or "일반 음식").." · "..quality.."</size>\n<b>"..(item.label or "음식").."</b>".."<size=12> · 눌러서 바닥에 놓기</size>"
    elseif canTake then
        local ids=stationItems(station);local food=state.items[ids[#ids]]
        local name=station.kind=="Supply" and state.metadata.ingredients[station.ingredients[1]] or (food and food.label or "접시")
        heldText="<size=14>소지품 · 빈손</size>\n<b>"..name.." 집기</b>"
    end
    if swap then
        heldText="<size=14>"..(item.label or "재료").." 반납</size>\n<b>"..state.metadata.ingredients[station.ingredients[1]].."로 교체</b>"
    end
    if working then
        heldText="<size=14>작업 중</size>\n<b>중단하려면 취소 버튼</b>"
    end
    if village then
        heldText="<size=14>마을 · "..(item and (item.label or "소지품 보관 중") or "빈손").."</size>\n<b>중앙 가게 문으로 걸어가면 입장</b>"
    end
    setText(this.KitchenTakeLabel,heldText)
    if not state then
        setText(this.Label,"<b>플레이어 연결 중</b>");setText(this.TimerLabel,"--:--")
        setText(this.GoldLabel,"팀 골드 -- G")
        for _,label in ipairs({this.RecipeDetails,this.Order2,this.Order3,this.Order4}) do setText(label,"") end
        return
    end
    local connected=0;for id,other in pairs(state.participants) do if id~=p.id and other.connected then connected=connected+1 end end
    local status=running and "영업 중" or (({Lobby="동료 입장 대기",Suspended="일시정지",Closed="영업 마감",TechnicalAbort="연결 중단"})[state.phase] or state.phase)
    if state.phase=="Lobby" and state.metadata.startCountdown then status="시작까지 "..state.metadata.startCountdown.."초" end
    if not fresh then status="서버 연결 확인 중" end
    status=(village and "마을 · " or "요리 가게 · ")..status
    local specialty=p.role=="P1" and "임무 음식 준비" or "인계·위험 실행"
    setText(this.Label,"<b>"..p.role.." · "..specialty.."</b>\n<size=14>동료 "..(connected>0 and "연결됨" or "대기 중").."  |  "..status.."</size>")
    local labels={this.RecipeDetails,this.Order2,this.Order3,this.Order4}
    for i,id in ipairs(state.metadata.stage.orderTables) do
        local order=tableOrder(state.stations[id])
        setText(labels[i],"")
        renderOrderVisual(i,order)
    end
    local remaining=math.max(0,state.metadata.stage.duration-state.stageTime)
    local warning=running and remaining<=30
    setText(this.TimerLabel,"<size=12>"..(not fresh and "연결 확인" or (state.phase=="Suspended" and "일시정지" or (warning and "마감 임박" or "영업"))).."</size> <size=24><b>"..
        (warning and "<color=#BA472D>" or "")..clockText(remaining)..(warning and "</color>" or "").."</b></size>")
    setText(this.GoldLabel,"<size=12>팀 골드</size> <size=20><b>"..string.format("%.0f",state.metadata.gold).." G</b></size>")
    if elapsed<noticeUntil and notice:find("Rejected",1,true) then setText(this.KitchenTakeLabel,"<size=14>"..notice.."</size>") end
end
-- Authorized read-only snapshot for the local presentation companion.
function this.GetPresentationState()
    local station,distance=nearest()
    return state,state~=nil and elapsed-lastSnapshot<=3,station,distance
end
-- World models are projections of server-owned food IDs, never pickup authority.
---@type table<string, table>
local foodVisuals = {}
local function updateFoodVisuals()
    if not state then return end
    local characters,byConnection={},{}
    local service=this.serviceApi.playerService
    for _,player in ipairs(service:GetPlayers()) do
        if player.character then byConnection[tostring(player.id)]=player.character end
    end
    for actorId,view in pairs(state.metadata.actorViews or {}) do
        characters[actorId]=byConnection[tostring(view.connectionId)]
    end
    local localPlayer=service.localPlayer
    if localPlayer and localPlayer.character then characters[state.participantId]=localPlayer.character end
    local wanted = {}
    for id, food in pairs(state.items) do
        if food.location ~= "Consumed" and food.location ~= "Discarded" then wanted[id] = food end
    end
    for id, order in pairs(state.orders) do
        if order.state == "Served" then wanted["plate:"..id] = {quality="Dirty",location=order.tableId} end
    end
    for id, view in pairs(foodVisuals) do
        local food = wanted[id]
        if not food or food.quality ~= view.quality or food.recipeId ~= view.recipeId then
            view.entity:SetActive(false)
            view.entity:Destroy()
            foodVisuals[id] = nil
        end
    end
    for id, food in pairs(wanted) do
        local position, rotation
        local character = food.ownerId and characters[food.ownerId]
        if character then
            local p, forward = character.position, character.forward
            position = sg.Vector3.New(p.x+forward.x*0.7,p.y+1.65,p.z+forward.z*0.7)
            rotation = character.rotation
        elseif food.ownerId then
            local pose=(state.metadata.actorViews or {})[food.ownerId]
            if pose and pose.position and pose.forward and pose.rotation then
                local p,f,r=pose.position,pose.forward,pose.rotation
                position=sg.Vector3.New(p.x+f.x*.7,p.y+1.65,p.z+f.z*.7)
                rotation=sg.Quaternion.New(r.x,r.y,r.z,r.w)
            end
        elseif food.location=="Ground" and food.groundPosition then
            local p=food.groundPosition
            position=sg.Vector3.New(p.x,p.y+.16,p.z)
            rotation=sg.Quaternion.New(0,0,0,1)
        else
            local station = state.stations[food.location]
            if station then
                local index=1
                for i,id in ipairs(stationItems(station)) do if id==food.id then index=i;break end end
                position = sg.Vector3.New(station.x+(index-1)*.35,station.y+1.575,station.z)
                rotation = sg.Quaternion.New(0,0,0,1)
            end
        end
        local view = foodVisuals[id]
        if position then
            if not view then
                local presentation=this.Presentation and this.Presentation:GetLua()
                local source=presentation and presentation.GetFoodSource and presentation.GetFoodSource(food.recipeId,food.quality,food.visualFamily)
                source=source or this["Food"..food.quality]
                local entity = source and this.serviceApi.world:Instantiate(source,position,rotation)
                if entity then
                    view = {entity=entity,quality=food.quality,recipeId=food.recipeId,bornAt=elapsed}
                    foodVisuals[id] = view
                end
            end
            if view then
                view.entity:SetActive(true)
                local age=elapsed-view.bornAt
                local lift=age<.3 and math.sin(age/.3*math.pi)*.12 or 0
                view.entity:SetTransform(sg.Vector3.New(position.x,position.y+lift,position.z),rotation)
            end
        elseif view then view.entity:SetActive(false) end
    end
end
local supplyVisuals={}
local crateKinds={Vegetables="carrots",Meat="steak",DessertBase="buns",Bun="buns",Patty="steak",
    Cheese="cheese",Dough="dough",Sauce="tomatoes",Pepperoni="pepperoni",Potato="potatoes",Mushroom="mushrooms",
    Greens="lettuce",Cup="buns",Cream="buns",Topping="buns"}
local function updateSupplyVisuals()
    if not state then return end
    for _,key in ipairs({"SupplyA","SupplyB","SupplyC","SupplyD","SupplyE","SupplyF","SupplyG"}) do
        local station=state.stations[key]
        if this.SuppliesRoot then
            local root=this.SuppliesRoot:Find("HF_Display_"..key)
            if root then
                root:SetActive(station~=nil)
                if station and not supplyVisuals[key] then
                    -- Apply the same authoritative pose to each Client collider and its spawned crate.
                    root:SetTransform(sg.Vector3.New(station.x,station.y,station.z),root.rotation)
                end
            end
        end
        if station and not supplyVisuals[key] and this.CrateLibrary then
            local source=this.CrateLibrary:Find("HF_Crate_"..(crateKinds[station.ingredients[1]] or "carrots"))
            if source then
                local entity=this.serviceApi.world:Instantiate(source,sg.Vector3.New(station.x,station.y+.04,station.z),sg.Quaternion.New(0,0,0,1))
                if entity then entity:SetActive(true);supplyVisuals[key]=entity end
            end
        end
    end
end
---@type sg.GameCamera|nil
local orderCamera=nil
local function updateOrderPositions()
    local playing=state and (state.phase=="Running" or state.phase=="Suspended")
    if playing and not orderCamera then orderCamera=this.serviceApi.world:Find("GameCamera",typeof(sg.GameCamera)) end
    for i=1,4 do
        local root=this["OrderRoot"..i]
        if root then
            local station=playing and state.stations["Table"..i] or nil
            local order=station and tableOrder(station)
            local show=order~=nil and orderCamera~=nil
            if show then
                local seat=station.customerSeat or station
                local point=orderCamera:WorldToScreenPoint(sg.Vector3.New(seat.x,seat.y+2.6,seat.z))
                show=point.z>0 and point.x>=0 and point.x<=orderCamera.pixelWidth
                    and point.y>=0 and point.y<=orderCamera.pixelHeight
                if show then
                    local ui=this.serviceApi.uiService
                    local depth=ui:WorldToScreenPoint(root.position).z
                    root.position=ui:ScreenToWorldPoint(sg.Vector3.New(point.x,point.y,depth))
                end
            end
            showUI("OrderRoot"..i,show==true)
        end
    end
end
---@param dt number
function this.OnUpdate(dt)
    disableLocalJump()
    elapsed=elapsed+dt; poll=poll+dt
    updateFoodVisuals()
    updateSupplyVisuals()
    updateOrderPositions()
    updateProgressPositions()
    if poll<0.2 then return end
    if this.Server and math.floor(elapsed)~=math.floor(elapsed-poll) then
        this.scriptObject:CallServer(this.Server,state and "Poll" or "Hello")
    end
    poll=0
    local station,distance=nearest()
    renderWorld()
    renderHUD(station,distance)
end
function this.OnDestroy()
    if input then input.OnButtonAction:RemoveListener(this.OnInput) end
    if this.InteractButton then this.InteractButton.onClick:RemoveListener(this.Interact) end
    if this.CancelButton then this.CancelButton.onClick:RemoveListener(this.Cancel) end
    if this.KitchenUse then this.KitchenUse.onClick:RemoveListener(this.Interact) end
    if this.KitchenTake then this.KitchenTake.onClick:RemoveListener(this.Take) end
    if this.KitchenCancel then this.KitchenCancel.onClick:RemoveListener(this.Cancel) end
end
