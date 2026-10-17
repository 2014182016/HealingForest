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
local function floorCommand(action,item)
    if not state or not item then return end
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
    local order=state.orders[station.id]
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
function this.OnStart()
    json = require("cjson")
    if this.ActionGaugeRoot then this.ActionGaugeRoot:SetActive(false) end
    if this.ActionGauge then this.ActionGauge.value=0 end
    if this.PromptRoot then this.PromptRoot:SetActive(false) end
    if this.CancelRoot then this.CancelRoot:SetActive(false) end
    if this.ReadyRoot then this.ReadyRoot:SetActive(false) end
    if this.MenuRoot then this.MenuRoot:SetActive(false) end
    if this.IngredientRoot then this.IngredientRoot:SetActive(false) end
    if this.PreviewRoot then this.PreviewRoot:SetActive(false) end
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
local function compactGauge(ratio)
    local filled=math.floor(ratio*12)
    return "<color=#8CFFD0>"..string.rep("|",filled).."</color><color=#566960>"..string.rep("|",12-filled).."</color>"
end
local function renderWorld()
    for _,key in ipairs(stationKeys) do
        local label=worldLabel(key)
        local station=state and state.stations[key]
        local progress=nil
        local fresh=state~=nil and elapsed-lastSnapshot<=3
        if station and fresh and (state.phase=="Running" or state.phase=="Suspended") then
            local taskId=state.locks and state.locks["station:"..key]
            local task=taskId and state.tasks[taskId]
            if task and task.state=="Running" then
                progress=taskProgress(task)
            else
                local food=nil
                for _,id in ipairs(stationItems(station)) do
                    local candidate=state.items[id]
                    if candidate and candidate.actionProgress then food=candidate;break end
                end
                for _,saved in pairs(food and food.actionProgress or {}) do
                    local valid=saved.quality==food.quality and saved.attemptId==food.attemptId and saved.duration>0 and saved.elapsed>0
                    local count=0
                    for id,token in pairs(saved.fingerprint or {}) do
                        count=count+1
                        local member=state.items[id]
                        if not member or member.token~=token or member.location~=key or member.ownerId then valid=false end
                    end
                    if saved.fingerprint and count~=#stationItems(station) then valid=false end
                    if valid then progress=math.max(0,math.min(1,saved.elapsed/saved.duration));break end
                end
            end
        end
        if label then
            label.text=progress~=nil and (compactGauge(progress).." "..tostring(math.floor(progress*100)).."%") or ""
        end
        local ref=this["Status"..key]
        if ref then ref:SetActive(label~=nil and progress~=nil) end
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
---@param station table|nil
---@param item table|nil
---@return string, boolean
local function actionHint(station,item)
    if not station then return item and "바닥에 놓기" or "이동",item~=nil end
    if station.kind=="Ground" then return "집기",true end
    if station.kind=="Supply" then
        return item and "음식을 내려놓을 곳으로 이동" or "아래 소지품 칸에서 재료 집기",false
    end
    if station.kind=="Trash" then return "소지 음식 폐기",item~=nil end
    if station.kind=="Table" then
        local order=state.orders[station.id];local recipe=order and state.metadata.recipes[order.recipeId]
        if item then
            local usable=order and order.state=="Active" and item.quality=="Ready" and item.recipeId==order.recipeId
            return usable and (recipe.label.." 서빙") or "주문 메뉴와 완성 여부 확인",usable==true
        end
        return order and order.state=="Served" and "소지품 칸에서 접시 회수" or "완성 음식을 가져오세요",false
    end
    if station.kind=="Wash" then return "접시 씻기",(item and item.quality=="Dirty" and not station.itemId) or (not item and station.itemId~=nil) end
    if station.operations then
        local ids=stationItems(station);local step=matchingStep(station,item,false)
        if item then
            if #ids>=(station.capacity or 1) then return "작업대가 가득 찼어요",false end
            local partial=matchingStep(station,item,true)
            local usable=partial~=nil or (station.kind=="Pass" and #ids==0)
            return step and (step.label.." 시작") or (usable and "재료 내려놓기" or "다른 재료 또는 작업대가 필요해요"),usable
        end
        if step then return step.label.." 시작",true end
        return #ids>0 and "소지품 칸에서 음식 집기" or "재료를 가져오세요",false
    end
    return "작업대로 이동",false
end
local hiddenSystemUI={}
local function hideUnusedControls()
    -- These exact Scene controls are separate from the movement joystick.
    for _,name in ipairs({"Btn_Action_Jump","Btn_Action_Dash","QuickSlotBarUI","HF_MissionPicture"}) do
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
local function orderText(order,index,fresh)
    if not order then return "T"..index.."  --:--" end
    local recipe=state.metadata.recipes[order.recipeId]
    local progress=({Served="서빙 완료 · 접시 회수",Washing="접시 세척 중"})[order.state]
    if not progress then
        local stepIndex=0
        for _,food in pairs(state.items) do
            if food.orderId==order.id and food.recipeId==order.recipeId and food.location~="Consumed" and food.location~="Discarded" then
                if food.quality=="Ready" then stepIndex=math.max(stepIndex,#recipe.steps) end
                for i,step in ipairs(recipe.steps) do if food.stepId==step.id then stepIndex=math.max(stepIndex,i) end end
            end
        end
        progress=stepIndex==#recipe.steps and "완성 · 서빙 대기" or (stepIndex>0 and ("조리 "..stepIndex.."/"..#recipe.steps) or "조리 대기")
        for _,task in pairs(state.tasks) do
            if task.recipeId==order.recipeId and state.items[task.itemId] and state.items[task.itemId].orderId==order.id and task.state=="Running" then
                local ratio=taskProgress(task)
                progress=(task.label or "조리 중").." "..math.floor(ratio*100).."%";break
            end
        end
    end
    local remaining=math.max(0,(order.deadline or state.metadata.stage.duration)-state.stageTime)
    local status=({Served="회수",Washing="세척"})[order.state] or
        (progress:find("완성",1,true) and "완성" or (progress:match("(%d+)%%") and progress:match("(%d+)%%").."%" or "대기"))
    return "<b>T"..index.."</b>  "..(fresh and clockText(remaining) or "--:--").."\n<size=11>"..recipe.label.." · "..status.."</size>"
end
local function renderHUD(station,distance)
    hideUnusedControls()
    local fresh=state~=nil and elapsed-lastSnapshot<=3
    local running=fresh and state.phase=="Running"
    local p=state and state.participants[state.participantId];local item=p and heldItem(p)
    local task=p and p.taskId and state.tasks[p.taskId]
    local working=task and task.state=="Running"
    local near=running and station and distance<=station.range
    local hint,usable=actionHint(near and station or nil,item)
    local equipmentId=near and state.locks["station:"..station.id]
    local equipment=equipmentId and state.tasks[equipmentId]
    local cancelTask=working and task or nil
    if equipment and equipment.participantId==p.id then cancelTask=equipment end
    if equipment then hint=equipment.label or "조리 중";usable=false end
    if working then hint=task.label or "작업 중";usable=false end
    if pending then hint="요청 확인 중";usable=false end
    showUI("ActionGaugeRoot",false);showUI("PromptRoot",false);showUI("CancelRoot",false)
    showUI("MenuRoot",false);showUI("IngredientRoot",false)
    showUI("CancelActionRoot",running and cancelTask~=nil)
    if this.KitchenUse then this.KitchenUse.interactable=running and usable and not pending and not working or false end
    local canTake=near and not item and not working and not pending and not equipment and
        (station.kind=="Supply" or #stationItems(station)>0 or (station.kind=="Table" and state.orders[station.id] and state.orders[station.id].state=="Served"))
    if this.KitchenTake then this.KitchenTake.interactable=running and not working and not pending and (item~=nil or canTake) or false end
    if this.KitchenCancel then this.KitchenCancel.interactable=running and cancelTask~=nil or false end
    setText(this.KitchenUseLabel,hint=="집기" and "집기" or (usable and hint or "상호작용"))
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
    setText(this.KitchenTakeLabel,heldText)
    if not state then
        setText(this.Label,"<b>플레이어 연결 중</b>");setText(this.TimerLabel,"--:--")
        setText(this.GoldLabel,"미션 골드\n-- G")
        for _,label in ipairs({this.RecipeDetails,this.Order2,this.Order3,this.Order4}) do setText(label,"--:--") end
        return
    end
    local connected=0;for id,other in pairs(state.participants) do if id~=p.id and other.connected then connected=connected+1 end end
    local status=running and "영업 중" or (({Lobby="동료 입장 대기",Suspended="일시정지",Closed="영업 마감",TechnicalAbort="연결 중단"})[state.phase] or state.phase)
    if state.phase=="Lobby" and state.metadata.startCountdown then status="시작까지 "..state.metadata.startCountdown.."초" end
    if not fresh then status="서버 연결 확인 중" end
    local specialty=p.role=="P1" and "임무 음식 준비" or "인계·위험 실행"
    setText(this.Label,"<b>"..p.role.." · "..specialty.."</b>\n<size=14>동료 "..(connected>0 and "연결됨" or "대기 중").."  |  "..status.."</size>")
    local labels={this.RecipeDetails,this.Order2,this.Order3,this.Order4}
    for i,id in ipairs(state.metadata.stage.orderTables) do
        local order=state.orders[id]
        setText(labels[i],orderText(order,i,fresh))
        local icon=this["OrderIcon"..i]
        if icon then
            local ok,raw=icon:GetComponentByType(typeof(sg.UI.RawImage))
            local recipe=order and state.metadata.recipes[order.recipeId]
            local family=recipe and recipe.visualFamily or "Stew"
            if order and order.recipeId:find("Burger") then family="Burger"
            elseif order and order.recipeId:find("Pizza") then family="Pizza" end
            if ok and raw then raw.texture=this["Icon"..family] or this.IconStew end
        end
    end
    local remaining=math.max(0,state.metadata.stage.duration-state.stageTime)
    local warning=running and remaining<=30
    setText(this.TimerLabel,"<size=14>"..(warning and "마감 임박" or "영업 시간").."</size>\n<size=34><b>"..
        (warning and "<color=#BA472D>" or "")..clockText(remaining)..(warning and "</color>" or "").."</b></size>")
    setText(this.GoldLabel,"<size=14>미션 골드</size>\n<size=28><b>"..string.format("%.0f",state.metadata.gold).." G</b></size>")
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
        if order.state == "Served" then wanted["plate:"..id] = {quality="Dirty",location=id} end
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
            if root then root:SetActive(station~=nil) end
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
---@param dt number
function this.OnUpdate(dt)
    elapsed=elapsed+dt; poll=poll+dt
    updateFoodVisuals()
    updateSupplyVisuals()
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
